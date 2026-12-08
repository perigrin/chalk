# ABOUTME: run_all compiles every probe's wire up front through B::SoN's fork server (SoN::WireBatch)
# ABOUTME: when SON_XS names the built XS; run_probe reads the wire it is handed, and the verdicts hold.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempdir);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe run_all read_baseline $DIR);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# WHY. Loading perl and B::SoN is most of a probe's compile; the fork server
# loads it once (B::SoN's docs/memory/a-fork-server-unit-is-not-the-main-program.md)
# and its wires are -MO's, byte for byte. The probes gate compiled 23594 of them
# one -MO at a time.
my $dir = tempdir( CLEANUP => 1 );
sub write_file ( $name, $src ) {
    open my $o, '>', "$dir/$name" or die $!;
    print $o $src;
    close $o;
    return "$dir/$name";
}

# THE WIRE HANDED IN IS THE ONE RUN: a probe printing "a" with the wire of a
# program printing "b" is WRONG -- run_probe did not compile its own.
{
    my $a = write_file( 'a.pl', qq{print "a\\n";\n} );
    my $b = write_file( 'b.pl', qq{print "b\\n";\n} );
    my $wire = "$dir/b.json";
    system(qq{$^X -I$SON -MO=-q,SoN,json,not_package=SoN $b > $wire 2>$wire.err}) == 0 or die 'compile b';
    my $r = run_probe( $a, { out => $wire, status => 0 } );
    is( $r->[0], 'WRONG', 'the wire handed in is the one lowered and run' ) or diag "@$r";
    is( run_probe( $a, { out => "$dir/none.json", status => 14 } )->[0], 'SAME', 'a timed-out precompile: run_probe compiles it itself' );
}

# THE VERDICTS HOLD with the fork server's wires, on a sample of probes.
SKIP: {
    my $xs = $ENV{SON_XS} // "$SON/../blib/arch";
    skip "no built XS at $xs (SON_XS, or perl Makefile.PL && make in B::SoN)", 1 unless -e "$xs/auto/SoN/SoN.so";
    local $ENV{SON_XS} = $xs;
    my $base  = read_baseline();
    my @names = ( sort keys $base->%* )[ map { $_ * 997 } 0 .. 19 ];
    my $res   = run_all( [ map {"$DIR/$_.pl"} @names ], jobs => 2 );
    is_deeply( [ map { $res->{$_}[0] } @names ], [ map { $base->{$_}[0] } @names ], 'twenty probes: the verdicts BASELINE.tsv records' );
}

done_testing;
