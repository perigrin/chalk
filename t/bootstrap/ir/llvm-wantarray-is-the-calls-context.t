# ABOUTME: wantarray is the context its call was made in -- 1, false, undef -- and undef
# ABOUTME: at the top level: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

use Chalk::CodeGen::Pipeline ();

# The whole program through B::SoN, chalk's pipeline and lli; its stdout.
sub through_llvm ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) {
        my $g = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0] or return ();
        return ([ 'main::__PROGRAM__', $ret ]);
    };
    my ($units, undef, undef, $err) =
        Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    die "load: $err\n" if $err;
    die "lower: $units->[0]{err}\n" unless $units->[0]{ok};
    my ($lf, $ll) = Chalk::Test::Temp->file('.ll');
    print $lf $units->[0]{ll};
    close $lf;
    my $out = qx($LLI $ll 2>&1);
    die "lli exited " . ($? >> 8) . ": $out" if $?;
    return $out;
}


# wantarray had no lowering (pvm 271, 003).
for my $src (
    q{my $w = wantarray; my @seen = ($w); print scalar(@seen), defined $w ? "d" : "u", "\n";},
) {
    my $want = qx($^X -e '$src');
    my $got = eval { through_llvm($src) };
    is($got, $want, "perl's answer for $src") or diag $@;
}

# caller at the top level is undef, and the empty list (pvm 272).
{
    my $src = q{my $s = caller; my @l = caller; my @one = $s; print scalar @one, " ", scalar @l, defined $s ? "d" : "u", "\n";};
    my $want = qx($^X -e '$src');
    my $got = eval { through_llvm($src) };
    is($got, $want, "perl's answer for $src") or diag $@;
}

# wantarray IN A SUB is a read of its context input: list, scalar, or void
# (perl's undef) -- producer docs/research/2026-12-05-list-assign-targets-and-the-caller-s-context.md.
{
    my $src = q{sub c { my $w = wantarray; print defined $w ? ($w ? "list" : "scalar") : "void", "\n"; defined $w ? ($w ? "list" : "scalar") : "void" } my @l = c(); my $s = c(); c(); print "$l[0] $s\n";};
    my $want = qx($^X -e '$src');
    my $got = eval { through_llvm($src) };
    is($got, $want, "perl's answer for $src") or diag $@;
}

done_testing;
