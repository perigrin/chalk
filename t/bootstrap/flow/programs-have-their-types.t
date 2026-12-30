# ABOUTME: Chalk::IR::Analysis::Flow on t/corpus/flow: each type holds what perl has there, and wider.tsv lists
# ABOUTME: those wider than the marked one; the order of the work and less certain input narrow nothing.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(flow_cases wires graphs probed marked values_under_perl);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# rows($file) -> its lines, cut at the tabs.
my sub rows ($file) {
    open my $in, '<:utf8', "t/corpus/flow/$file" or die "t/corpus/flow/$file: $!\n";
    chomp( my @line = <$in> );
    return map { [ split /\t/ ] } @line;
}
my %listed = map { ( "$_->[0]\t$_->[1]" => $_->[3] ) } rows('wider.tsv');
# What B::SoN's graph has wrong, no analysis of it has right; nor what the graph does not show: that a match
# writes %+, that a write to an argument may die and a STORE too, the code of a format and of a pattern made
# at run time. T2 refuses these five by name.
my %differs = map { ( $_->[0] => 1 ) } rows('differs.tsv');
$differs{$_} = 1 for qw(278-a-copy-of-a-named-capture-is-a-key-of-its-own 296-a-write-to-an-argument-may-die
    417-a-store-that-dies-ends-the-path 439-the-code-in-a-format-may-write 441-a-pattern-made-at-run-time-may-run-code);

# (the same shuffles every time)
my $seed = 42;
my sub any_of ($n) { $seed = ( $seed * 1103515245 + 12345 ) % 2147483648; return int( $seed / 65536 ) % $n }

my @cases = flow_cases();
my $wire  = wires( \@cases );
my ( @narrow, @lost, @order, @certain, @other );
my ( $right, $blurred ) = ( 0, 0 );
for my $case (@cases) {
    my ( $bytes, $why ) = $wire->{ $case->{name} }->@*;
    my $graphs = length $bytes ? eval { graphs($bytes) } : undef;
    next unless $graphs;    # (flow-programs-are-translated.t has these)
    my @whole  = ( whole => !grep { /\bUnseen\b/ } $case->{lines}->@* );
    my $flow   = Chalk::IR::Analysis::Flow->run( $graphs, @whole );
    my @found  = ('Scalar') x $case->{marks}->@*;
    my %list;
    my $probed = probed( $graphs, $flow, \%list );
    my @nodes  = $flow->nodes;

    for my $n ( sort { $a <=> $b } keys %$probed ) {
        my $mark  = $case->{marks}[$n];
        my $found = $flow->joined( map { $_->@* } $probed->{$n}->@* )->kinds;
        my $want  = marked( $mark->{type} );
        my $at    = "$case->{name}\t$mark->{line}";
        my $was   = delete $listed{$at};
        $found[$n] = join '|', map { $_ eq 'List' ? ( 'Scalar', 'List[Scalar...]' ) : $_ } split /\|/, $found->text;
        if    ( !$found->holds( $want->{type} ) && !$mark->{wide} && !$differs{ $case->{name} } ) { push @narrow, "$at: marked $mark->{type}, found " . $found->text }
        # (one that says a position is always there says more than its mark)
        elsif ( $mark->{type} =~ /\AList\[/ && ( $list{$n} eq $mark->{type} =~ s/ //gr || $list{$n} eq $mark->{type} =~ s/[ ?]//gr ) ) { $right++; push @other, "$at is right now" if defined $was }
        elsif ( $want->{whole} && ( $found == $want->{type} || $mark->{wide} && $want->{type}->holds($found) ) ) { $right++; push @other, "$at is right now" if defined $was }
        elsif ( ( $was // '' ) ne $found->text ) { push @other, join "\t", $at, $mark->{type}, $found->text }
    }

    if ( !$differs{ $case->{name} } ) {
        for my $run ( $case->{runs}->@* ) {
            push @lost, map { "$case->{name}\t$case->{marks}[ $_->[0] ]{line}: found $found[ $_->[0] ], perl has $_->[2]" } grep { !$_->[1] } values_under_perl( $case, $run, @found );
        }
    }

    # in another order
    my $again = Chalk::IR::Analysis::Flow->run( $graphs, @whole, pick => \&any_of );
    push @order, $case->{name} if grep { $flow->type_of($_)->kinds != $again->type_of($_)->kinds } @nodes;

    # one thing at a time less certain: a constant that may be anything, a test that may go either way
    my @blur = $flow->can_be_less_certain;
    for ( 1 .. ( @blur > 4 ? 4 : @blur ) ) {
        my $one  = splice @blur, any_of( scalar @blur ), 1;
        my $less = Chalk::IR::Analysis::Flow->run( $graphs, @whole, uncertain => $one );
        $blurred++;
        push @certain, $case->{name} if grep { !$less->type_of($_)->holds( $flow->type_of($_) ) } @nodes;
    }
}
is( join( "\n", @narrow ),  '', 'no type is narrower than the marked one' );
is( join( "\n", @lost ),   '', 'every value perl has is in the type found' );
is( join( ', ', @order ),   '', 'the order of the work changes no type' );
is( join( ', ', @certain ), '', "less certain input makes no type narrower ($blurred tried)" );
is( join( "\n", @other ),   '', 'wider.tsv lists each type that is wider, as it is' );
is( join( ', ', sort keys %listed ), '', '... and nothing else' );
ok( $right > 0 && $blurred > 100, "$right marks have the marked type" );

done_testing;
