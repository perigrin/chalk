# ABOUTME: Each read of a tied `my` scalar is a FETCH, and a tied element's ++ FETCHes once: the
# ABOUTME: count perl's, in a loop too (B::SoN: tied($c)->FETCH pinned; audit 8 R26).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
require Chalk::CodeGen::Pipeline;

# run($cmd) -> [stdout, stderr, exit code]
sub run ($cmd) {
    my (undef, $ef) = tempfile(UNLINK => 1);
    my $out = qx($cmd 2>$ef);
    my $code = $? >> 8;
    my $err = do { local (@ARGV, $/) = $ef; <> } // '';
    return [ $out, $err, $code ];
}

# lower($src) -> (ll or undef, the .pl, why): through T2 alone
sub lower ($src) {
    my ($fh, $pl) = tempfile(SUFFIX => '.pl', UNLINK => 1);
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,json $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = $units->[0] // {};
    my $ll = !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef;
    return ($ll, $pl, $err // $u->{path_why} // $u->{err});
}

# as_perl([src, name], ...): each through T2 alone, its output, message and exit code perl's.
sub as_perl (@cases) {
    for my $case (@cases) {
        my ($src, $name) = @$case;
        my ($ll, $pl, $why) = lower($src);
        ok(defined $ll, "$name: lowered through T2") or diag $why;
        next unless defined $ll;
        my ($lf, $llp) = tempfile(SUFFIX => '.ll', UNLINK => 1);
        print $lf $ll; close $lf;
        my $got  = run("timeout 20 $LLI $llp");
        my $want = run("$^X $pl");
        is($got->[0], $want->[0], "$name: perl's output");
        is($got->[1], $want->[1], "$name: perl's message");
        is($got->[2], $want->[2], "$name: perl's exit code");
    }
}

my $C = q{package Cnt; sub TIESCALAR { my $v = 0; bless \$v, shift } sub FETCH { ++${$_[0]} } package main; tie my $c, "Cnt"; };
my $H = q{package TH; my $n = 0; sub TIEHASH { bless {}, shift } sub FETCH { print "F\n"; ++$n } sub STORE { print "S $_[2]\n" } package main; tie my %h, "TH"; };
as_perl(
    [ $C . q{for (1 .. 3) { my $v = $c } print $c, "\n";}, 'a read in a loop, unused' ],
    [ $C . q{my $v = $c; $v = $c; print $c, "\n";}, 'two reads, unused' ],
    [ $C . q{my $i = 0; while ($i++ < 3) { my $v = $c } print $c, "\n";}, 'in a while' ],
    [ $H . q{my $x = $h{a} + $h{a}; $h{a} = 5; $h{a}++; my $y = $h{b}--; ++$h{c}; print "$x $y ", $h{a}, "\n";}, 'a tied element read, ++ and --' ],
);
done_testing;
