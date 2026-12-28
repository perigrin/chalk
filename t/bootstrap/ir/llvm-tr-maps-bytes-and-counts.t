# ABOUTME: tr/// maps each byte of its from-list to its to-list (ranges; a short to-list
# ABOUTME: repeats its last) and counts the matches: B::SoN -> chalk -> lli == perl.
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

# Transliterate had no lowering (pvm 374 375 390).
for my $c (
    [ q{my $t = "a.c"; my $c = ($t =~ tr/./Z/); print "both $t $c\n";} ],
    [ q{my $t = "Hello World"; (my $u = $t) =~ tr/a-z/A-Z/; print "$u $t\n";} ],
    [ q{my $s = "banana"; my $n = ($s =~ tr/a//); print "$n $s\n";} ],
    [ q{my $s = "abcdef"; $s =~ tr/a-f/xy/; print "$s\n";} ],
    [ q{my $s = "abcabc"; my $n = ($s =~ tr/ab/x/d); print "$n $s\n";} ],
    [ q{my $s = $ENV{NOPE} // "a.c"; my $t = $s; my $n = ($t =~ tr/./Z/); my $u = $s; $u =~ s/./Z/; print "$t $n $u\n";} ],
) {
    my ($src) = @$c;
    my $want = qx($^X -e '$src');
    my $got = eval { through_llvm($src) };
    is($got, $want, "perl's answer for $src") or diag $@;
}

# Not built: /s and /c -- refused by name.
for my $src (q{my $s = "aabb"; $s =~ tr/a-z//s; print "$s\n";},
             q{my $s = "abc"; $s =~ tr/a//c; print "$s\n";}) {
    eval { through_llvm($src) };
    like($@, qr/GAP: /, "refused: $src");
}

done_testing;
