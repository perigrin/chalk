# ABOUTME: A sub whose last statement is `last LABEL` (Test::More's skip) leaves its caller's
# ABOUTME: block of that label: the callee returns, the caller's Leave goes to the block's end.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

# WHY. Test::Chalk's skip prints its "ok N # skip" lines and leaves the
# caller's SKIP block with `last SKIP`, from inside the sub. B::SoN marks
# the sub's way out an Unwind with `leave` (no die), and follows each call
# with a Leave whose edge joins the block's end. Lowered as a return in the
# sub and a branch past the block in the caller: no inlining.
my $S = q{our $g = 1; sub sk { local $g = 2; print "s $g\n"; last SKIP } };
my @cases = (
    [ $S . q{SKIP: { sk(); print "no\n" } print "after $g\n";}, 'a call of its own' ],
    [ $S . q{my $c = 1; SKIP: { sk() if $c; print "no\n" } print "after $g\n";}, 'a call if C, taken' ],
    [ $S . q{my $c = 0; SKIP: { sk() if $c; print "yes\n" } print "after $g\n";}, 'a call if C, not taken' ],
    [ $S . q{my $c = 0; SKIP: { sk() unless $c; print "no\n" } print "after $g\n";}, 'a call unless C' ],
    [ q{use v5.36; no warnings "exiting"; my $n = 0; sub sk ($w, $k) { for my $i (1 .. $k) { $n++; print "ok $n # skip $w\n" } last SKIP } my $c; SKIP: { sk("none", 2) unless defined $c; print "no\n" } print "after $n\n";}, 'the skip shape' ],
);
for my $case (@cases) {
    my ($src, $name) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh "no warnings 'exiting';\n$src"; close $fh;
    my $want = qx($^X $pl 2>&1);
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = $units->[0] // {};
    my $ll = !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef;
    ok(defined $ll, "$name: lowered through T2") or diag $err // $u->{path_why} // $u->{err};
    next unless defined $ll;
    my ($lf, $llp) = Chalk::Test::Temp->file('.ll');
    print $lf $ll; close $lf;
    is(scalar qx(timeout 20 $LLI $llp 2>&1), $want, "$name: perl's output");
}
done_testing;
