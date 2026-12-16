# ABOUTME: A can() whose value is only ever tested hands back no code value: an indirect call
# ABOUTME: elsewhere no longer refuses the program for the subs never loaded (can_ok and lives, which calls its block).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

# WHY. A sub never loaded is in its stash for can() to find, but its code
# is not there: a program that may call what can() hands back was refused
# wherever it made any indirect call at all. can_ok tests can()'s value
# and nothing more, and lives calls the block it is given -- together,
# refused. Only a can() value that goes on past a test may be called.
sub lower ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -Ilib -It/lib -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = $units->[0] // {};
    return ( $pl, !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef, $err // $u->{path_why} // $u->{err} // '' );
}

{
    my ($pl, $ll, $why) = lower(q{use v5.36; use Test::Chalk; sub run ($c) { $c->() } run(sub { pass("called") }); can_ok("Test::Chalk", "ok"); done_testing;});
    ok(defined $ll, 'can_ok and a code value called: lowered through T2') or diag $why;
    if (defined $ll) {
        my ($lf, $llp) = Chalk::Test::Temp->file('.ll');
        print $lf $ll; close $lf;
        is(scalar qx(timeout 20 $LLI $llp 2>&1), scalar qx($^X -Ilib -It/lib $pl 2>&1), "... and prints perl's output");
    }
}
{
    my (undef, $ll, $why) = lower(q{use Test::Chalk; my $f = Test::Chalk->can($ARGV[0] // "pass"); $f->("x") if $f; done_testing;});
    ok(!defined $ll, 'a can() value called stays refused');
    like($why, qr/can\(\) may hand back a sub not loaded/, '... by name');
}
done_testing;
