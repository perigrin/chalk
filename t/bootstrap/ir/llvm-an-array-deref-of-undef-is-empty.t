# ABOUTME: @{ $h{missing} } of an element read known undef is an empty list, as perl's
# ABOUTME: rvalue @{ undef } is; COUNTED it is undef.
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

# `@{ undef }` read is an empty list; counted it is undef, not the 0 of an
# empty array: both are printed as perl prints them.
for my $src (
    q{my %h = (n => [1]); print scalar(@{ $h{z} }), "|\n";},
    q{my %h = (n => [1]); my $n = @{ $h{z} }; print defined $n ? "a count" : "undef", "\n";},
    q{my %h = (n => [1]); my @l = @{ $h{z} }; print scalar(@l), "|", join(",", @{ $h{z} }), "|", scalar(@{ $h{n} }), "|", join(",", @{ $h{n} }), "\n";},
) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $want = qx($^X $pl 2>/dev/null);
    is(eval { through_llvm($src) }, $want, "as perl: $src") or diag $@;
}

done_testing;
