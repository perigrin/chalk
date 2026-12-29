# ABOUTME: Reads the programs of t/corpus/flow with the types they are marked with, runs them under perl,
# ABOUTME: and puts a call of main::PROBE in place of each mark, whose argument an analysis is asked about.
package Chalk::Test::FlowCase;
use v5.42.0;
use utf8;
use Chalk::Test::Temp;

# (perl's own lexical import, which B::SoN and T2 compile)
sub import ( $class, @names ) {
    my %sub = ( flow_cases => \&flow_cases, values_under_perl => \&values_under_perl, wires => \&wires, graphs => \&graphs, probed => \&probed, printing => \&printing );
    no warnings 'experimental::builtin';
    builtin::export_lexically( $_ => $sub{$_} // die "$_ is not exported by $class" ) for @names;
    return;
}

my $DIR = 't/corpus/flow';

# flow_cases() -> ({ name, title, runs, marks, lines }, ...): marks has a { line, expr, type } for each
# `#: EXPR  TYPE` and `#~ EXPR  TYPE`; lines is the program with a probe in place of each.
sub flow_cases () {
    my @case;
    for my $file ( sort glob "$DIR/programs/*.pl" ) {
        open my $fh, '<:encoding(UTF-8)', $file or die "$file: $!\n";
        chomp( my @line = <$fh> );
        my %c = ( name => $file =~ s{.*/|\.pl\z}{}gr, title => $line[0] =~ s/\A# //r, runs => [''], marks => [] );
        $c{runs} = [ map { s/\A\s+|\s+\z//gr } split /\|/, $1 ] if $line[1] =~ /\A# runs:(.*)/;
        for my $k ( 0 .. $#line ) {
            my ( $pad, $expr, $type ) = $line[$k] =~ /\A(\s*)#[:~]\s+(\S+)\s{2,}(\S.*?)\s*\z/ or next;
            my $n = $c{marks}->@*;
            push $c{marks}->@*, { line => $k + 1, expr => $expr, type => $type };
            # (in the context its type is of)
            $line[$k] = "${pad}main::PROBE($n, " . ( $type =~ /\AList\[/ ? $expr : "scalar($expr)" ) . ');';
        }
        $c{lines} = \@line;
        push @case, \%c;
    }
    return @case;
}

sub _write ( $path, @line ) {
    open my $fh, '>:encoding(UTF-8)', $path or die "$path: $!\n";
    print $fh map { "$_\n" } @line;
    close $fh or die "$path: $!\n";
    return $path;
}

# values_under_perl($case, $run) -> ([N, fits, what], ...): the values perl has at mark N, in the
# order it gets there, whether each is in the mark's type, and what it is.
sub values_under_perl ( $case, $run ) {
    my $dir  = Chalk::Test::Temp->dir;
    my $file = _write( "$dir/p.pl", $case->{lines}->@* );
    local $ENV{FLOW_TYPES}  = join "\n", map { $_->{type} } $case->{marks}->@*;
    local $ENV{FLOW_REPORT} = "$dir/report";
    my @cmd = ( $^X, '-Ilib', '-It/lib', "-I$DIR/lib", '-MChalk::Test::FlowValues=probe', $file, split ' ', $run );
    system "@{[ map { quotemeta } @cmd ]} >/dev/null 2>&1 </dev/null";
    open my $in, '<', "$dir/report" or die "$case->{name}: no report: $!\n";
    chomp( my @seen = <$in> );
    return map { [ split /\t/, $_, 3 ] } @seen;
}

# wires(\@cases, $jobs) -> { name => [WIRE, WHY] }: what B::SoN makes of each program, or why it refuses.
# The title's line defines the probe: a sub that is read, and does nothing.
sub wires ( $cases, $jobs = 3 ) {
    require Chalk::CodeGen::Harness::AuditProbe;
    my $dir = Chalk::Test::Temp->dir;
    mkdir "$dir/w";
    my %file = map {
        my ( undef, @line ) = $_->{lines}->@*;
        # (a copy is handed on: given $x itself, a call that perl lets write it, $x would live in memory)
        s/main::PROBE\((\d+), scalar\((.*)\)\);\z/main::PROBE($1, my \$probe_$1 = $2);/ for @line;
        ( $_->{name} => _write( "$dir/$_->{name}.pl", 'sub main::PROBE { return }', @line ) )
    } @$cases;
    local $ENV{PERL5LIB} = join ':', "$ENV{PWD}/$DIR/lib", $ENV{PERL5LIB} // ();
    my $made = Chalk::CodeGen::Harness::AuditProbe::precompile( [ map { $file{ $_->{name} } } @$cases ], "$dir/w", $jobs, 60 );
    my %wire;
    for my $c (@$cases) {
        my $out  = $made->{ $file{ $c->{name} } }{out};
        my $wire = Chalk::CodeGen::Harness::AuditProbe::_slurp($out);
        my $said = Chalk::CodeGen::Harness::AuditProbe::_slurp("$out.err");
        my ( $sub, $why ) = $said =~ /^B::SoN: skipped (\S+): (.*)/m;
        $wire{ $c->{name} } = [ $wire, length $wire ? '' : Chalk::CodeGen::Harness::AuditProbe::_one_line( defined $why ? "$sub: $why" : $said ) ];
    }
    return \%wire;
}

# printing($case) -> the program with each probe printing what it is given: kinds of references, not
# their addresses, so that two runs can be compared
sub printing ($case) {
    my ( undef, @line ) = $case->{lines}->@*;
    return join "\n", q{sub main::PROBE { my $n = shift; print $n; for my $v (@_) { print ' ', !defined $v ? 'undef' : ref $v ? ref $v : '[' . $v =~ s/\(0x[0-9a-f]+\)/(ADDRESS)/gr . ']' } print "\n" }}, @line, '';
}

# graphs($wire) -> its graphs by name, but those of Unseen: code no analysis may read.
sub graphs ($wire) {
    require Chalk::IR::Loader;
    my $g = Chalk::IR::Loader->load($wire);
    return { map { ( $_ => $g->{$_} ) } grep { !/\AUnseen::/ } keys %$g };
}

# _copied($node) -> the value stored in a probe's copy, or the node where it is none
sub _copied ($node) {
    return $node unless $node->operation eq 'LexicalAccess' && ( $node->symbol // '' ) =~ /\Aprobe_/;
    for ( my $m = $node->mem_in; $m; $m = $m->mem_in ) {
        return $m->inputs->[1] if $m->operation eq 'Assign' && ( $m->inputs->[0]->symbol // '' ) eq $node->symbol;
    }
    die 'no store of the copy $' . $node->symbol . "\n";
}

# probed($graphs) -> { N => [node, ...] }: what each call of the probe at mark N is given.
sub probed ($graphs) {
    my %at;
    for my $name ( sort keys %$graphs ) {
        my $g = $graphs->{$name} or next;
        for my $call ( grep { $_->operation eq 'Call' && ( $_->name // '' ) eq 'main::PROBE' } $g->component ) {
            my ( $n, @given ) = $call->inputs->@*;
            push $at{ $n->value }->@*, [ map { _copied($_) } @given ];
        }
    }
    return \%at;
}

1;
