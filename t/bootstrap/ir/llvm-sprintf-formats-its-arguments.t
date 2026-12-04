# ABOUTME: sprintf with a constant format renders each conversion as perl does -- flags,
# ABOUTME: widths and precisions, * from the arguments: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

require Chalk::CodeGen::Pipeline;

# The whole program through B::SoN, chalk's pipeline and lli; its stdout.
sub through_llvm ($src) {
    my ($fh, $pl) = tempfile(SUFFIX => '.pl', UNLINK => 1);
    print $fh $src;
    close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,json $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) {
        my $g = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0] or return ();
        return ([ 'main::__PROGRAM__', $ret ]);
    };
    my ($units, undef, undef, $err) =
        Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    die "load: $err\n" if $err;
    die "lower: $units->[0]{err}\n" unless $units->[0]{ok};
    my ($lf, $ll) = tempfile(SUFFIX => '.ll', UNLINK => 1);
    print $lf $units->[0]{ll};
    close $lf;
    my $out = qx($LLI $ll 2>&1);
    die "lli exited " . ($? >> 8) . ": $out" if $?;
    return $out;
}

# sprintf was refused ("cannot lower op=Call builtin sprintf", pvm 085 086
# 336). The values come from %ENV so perl cannot fold them.
for my $c (
    [ q{my $n = $ENV{NOPE} // 5; print sprintf("%03d|%*d|%-*d|", $n, $n, $n, $n, $n), "\n";},           "005|    5|5    |\n" ],
    [ q{my $s = $ENV{NOPE} // "ab"; my $x = $ENV{NOPE} // 255; print sprintf("[%s][%5s][%-4s][%.1s][%x][%o][%%]", $s, $s, $s, $s, $x, $x), "\n";}, "[ab][   ab][ab  ][a][ff][377][%]\n" ],
    [ q{my $f = $ENV{NOPE} // 3.14159; print sprintf("%.2f %e %g %5.1f %+d", $f, $f, $f, $f, $f), "\n";}, "3.14 3.141590e+00 3.14159   3.1 +3\n" ],
    [ q{my %h = (a => 1); my @a = (2); my $x = sprintf("%s %d", $h{a}, $a[0]); $h{a} = 5; print "$x $h{a}\n";}, "1 2 5\n" ],
    # perl pads a string or a character with zeros under 0; C ignores the flag (audit 8 R24)
    [ q{my $s = $ENV{NOPE} // "y"; printf "%05s|%03s|%-05s|%05.1s|%03c|\n", $s, "abcd", $s, "ab", 65;}, "0000y|abcd|y    |0000a|00A|\n" ],
) {
    my ($src, $want) = @$c;
    my $p = qx($^X -e '$src');
    is($p, $want, 'the expectation is perl\'s');
    my $got = eval { through_llvm($src) };
    is($got, $want, "perl's answer for $src") or diag $@;
}

done_testing;
