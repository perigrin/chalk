# ABOUTME: A `local $!` or `local $?` in a program that reads neither but to put it back changes
# ABOUTME: nothing it can see: T2 lowers it as nothing (Test::Chalk's lives); a real read refuses.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

# WHY. T2 has no $! (errno) or $? (a child's status). Test::Chalk's lives
# does `local ($@, $!, $?)` so the block it runs leaves the caller's
# untouched; the local reads each to put it back, and that read was refused.
# Where nothing else in the program reads them, the save and the restore
# are all there is: no value of either is ever seen.
sub lower ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -Ilib -It/lib -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = $units->[0] // {};
    return ( $pl, !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef, $err // $u->{path_why} // $u->{err} // '' );
}

for my $case (
    [ q{sub f { local $!; print "a\n" } f(); print "b\n";}, 'local $!' ],
    [ q{sub f { local ($!, $?); print "a\n" } f(); print "b\n";}, 'local ($!, $?)' ],
    [ q{use Test::Chalk; ok(lives { 1 }, "lives"); done_testing;}, q{Test::Chalk's lives} ],
) {
    my ($src, $name) = @$case;
    my ($pl, $ll, $why) = lower($src);
    ok(defined $ll, "$name: lowered through T2") or diag $why;
    next unless defined $ll;
    my ($lf, $llp) = Chalk::Test::Temp->file('.ll');
    print $lf $ll; close $lf;
    is(scalar qx(timeout 20 $LLI $llp 2>&1), scalar qx($^X -Ilib -It/lib $pl 2>&1), "$name: perl's output");
}
for my $src ( q{sub f { local $!; print "a\n" } f(); print "[$!]\n";}, q{sub f { local $?; 1 } f(); print $? + 0, "\n";} ) {
    my (undef, $ll) = lower($src);
    ok(!defined $ll, "a read of it stays refused: $src");
}
done_testing;
