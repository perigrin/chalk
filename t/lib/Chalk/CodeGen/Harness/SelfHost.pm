# ABOUTME: The self-host ratchet: one chalk t/ file as a program through B::SoN, SoN::Verify,
# ABOUTME: chalk's T2 and lli, its TAP against perl's; the baseline and the gain or loss against it.
package Chalk::CodeGen::Harness::SelfHost;
use v5.42.0;
use Exporter 'import';
our @EXPORT_OK = qw(test_files ratchet_files modules_loaded run_one compare read_baseline write_baseline $BASELINE);

our $BASELINE = 't/data/self-host-baseline.tsv';
my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
my $INC = '-Ilib -It/lib' . ( -d 't/bootstrap/lib' ? ' -It/bootstrap/lib' : '' );

# The stages, the first one a file fails at (or TAP_SAME, the one that passes):
#   SKIP        the file string-evals generated code (owner: not compiled)
#   SON         B::SoN refused or wrote no wire
#   VERIFY      SoN::Verify found a broken rule in the program's graph
#   LOAD / T2   chalk's loader or its lowering refused
#   LLC / LLI   the LLVM IR does not assemble, or the program stopped
#   TAP_DIFFERS it ran and printed something else than perl
#   TAP_SAME    it printed perl's TAP
sub test_files () { return sort grep { !m{/data/} } split /\n/, qx(find t -name '*.t' -type f) }

# The ratchet's files: t/bootstrap/ir for now (owner); all of t/ later.
sub ratchet_files () { return grep { m{^t/bootstrap/ir/} } test_files() }

sub _slurp ($f) { open my $h, '<', $f or return ''; local $/; return <$h> // '' }
sub _one_line ($s) { $s //= ''; $s =~ s/\s+at \S+ line \d+.*//s; $s =~ s/\s+/ /g; $s =~ s/^\s+|\s+$//g; $s =~ s/^(?:GAP:\s*)+//; return substr( $s, 0, 300 ) }

# modules_loaded($file) -> how many modules perl has loaded by the end of a
# run of the file (chalk's and everyone else's: each is code chalk has to
# compile), from %INC in an END block: a `do` or `require` at run time counts,
# as grammar-conformance's harness does. (It runs the test: as long as the test.)
sub modules_loaded ($file) {
    my $n = qx(timeout 900 $^X $INC '-M-warnings;END{print STDERR "INC=", scalar(keys %INC), "\\n"}' $file 2>&1 >/dev/null </dev/null);
    return $n =~ /^INC=(\d+)$/m ? $1 : -1;
}

# run_one($file, $dir) -> [stage, why]. Work files go in $dir.
sub run_one ( $file, $dir ) {
    return [ 'SKIP', 'string eval' ] if _slurp($file) =~ /\beval\s+(?:\$|"|qq)/;
    ( my $k = $file ) =~ s{\W}{_}g;
    my $b = "$dir/$k";
    system("timeout 600 $^X -I$SON $INC -MO=-q,SoN,json,not_package=SoN $file > $b.json 2> $b.err");
    my $rc  = $? >> 8;
    my $err = _slurp("$b.err");
    return [ 'SON', _one_line($1) ] if $err =~ /skipped main::__PROGRAM__: (.*)/;
    return [ 'SON', $rc == 124 ? 'B::SoN timed out (600s)' : 'no wire: ' . _one_line( ( grep {/\S/} split /\n/, $err )[0] // "exit $rc" ) ]
        unless -s "$b.json";
    my $why = qx($^X -I$SON $INC -MChalk::CodeGen::Harness::SelfHost -e 'Chalk::CodeGen::Harness::SelfHost::_lower(\@ARGV)' $b.json $b.ll 2>/dev/null);
    chomp $why;
    return [ $1, _one_line($2) ] if $why =~ /^(VERIFY|LOAD|T2): (.*)/;
    return [ 'T2', "lowering died (exit " . ( $? >> 8 ) . ")" ] if $? || !-s "$b.ll";
    system("timeout 300 llc -filetype=obj -o /dev/null $b.ll > $b.llc 2>&1");
    return [ 'LLC', _one_line( _slurp("$b.llc") ) ] if $?;
    require Chalk::CodeGen::Harness::LLI;
    my $lli  = Chalk::CodeGen::Harness::LLI->path;
    my $got  = qx(timeout 300 $lli $b.ll 2>$b.lerr </dev/null);
    my $lrc  = $? >> 8;
    my $want = qx(timeout 900 $^X $INC $file 2>/dev/null </dev/null);
    return ['TAP_SAME'] if $got eq $want;
    return [ 'LLI', "exit $lrc: " . _one_line( ( split /\n/, _slurp("$b.lerr") )[-1] ) ] if $lrc;
    return [ 'TAP_DIFFERS', 'first got: ' . _one_line( ( split /\n/, $got )[0] ) ];
}

# (in a child: the wire verified, then lowered to $ll; prints `STAGE: why` and
# nothing when it wrote $ll)
sub _lower ( $json_file, $ll ) {
    require JSON::PP;
    require SoN::Verify;
    my $json = _slurp($json_file);
    my $wire = eval { JSON::PP->new->utf8->decode($json) } or do { say 'LOAD: undecodable JSON'; return };
    my ($v) = grep { $_->{graph} eq 'main::__PROGRAM__' } ( eval { SoN::Verify::verify($wire)->{violations} } // [] )->@*;
    do { say "VERIFY: $v->{rule}: $v->{detail}"; return } if $v;
    require Chalk::CodeGen::Pipeline;
    my $select = sub ( $graphs, $mop ) {
        my $g   = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0]              or return ();
        return ( [ 'main::__PROGRAM__', $ret ] );
    };
    my ( $units, undef, undef, $err ) = eval { Chalk::CodeGen::Pipeline->new->run_detail( $json, $select, program_mode => 1 ) };
    $err //= $@ if $@;
    do { say 'LOAD: ', _one_line($err); return } if $err;
    do { say 'LOAD: no program graph with a return'; return } unless @$units;
    my $u = $units->[0];
    do { say 'T2: ', _one_line( $u->{err} // 'lowering failed' ); return } unless $u->{ok};
    open my $o, '>', $ll or die $!;
    print $o $u->{ll};
    close $o;
}

# compare($baseline, $results) -> {passes, gained, lost}: $results holds the
# files run again ({file => [stage, ...]}); a file not run again keeps its
# baseline stage.
sub compare ( $base, $res ) {
    my %now = ( ( map { $_ => $base->{$_}[0] } keys %$base ), ( map { $_ => $res->{$_}[0] } keys %$res ) );
    my $pass = sub ($s) { ( $s // '' ) eq 'TAP_SAME' };
    return {
        passes => scalar( grep { $pass->( $now{$_} ) } keys %now ),
        gained => [ sort grep { $pass->( $now{$_} ) && !$pass->( $base->{$_} && $base->{$_}[0] ) } keys %$res ],
        lost   => [ sort grep { !$pass->( $now{$_} ) && $pass->( $base->{$_} && $base->{$_}[0] ) } keys %$res ],
    };
}

sub read_baseline ( $f = $BASELINE ) {
    my %b;
    open my $h, '<', $f or return {};
    while (<$h>) {
        next if /^#/;
        chomp;
        my ( $file, $stage, $why, $mods ) = split /\t/;
        $b{$file} = [ $stage, $why // '', $mods // -1 ];
    }
    return \%b;
}

sub write_baseline ( $b, $f = $BASELINE ) {
    open my $o, '>', $f or die "$f: $!";
    print $o "# file\tstage\twhy\tmodules loaded\n";
    print $o join( "\t", $_, $b->{$_}[0], $b->{$_}[1] // '', $b->{$_}[2] // -1 ), "\n" for sort keys %$b;
    close $o;
}

1;
