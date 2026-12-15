# ABOUTME: Scalar::Util's refaddr: the referent's address, one number for every
# ABOUTME: reference to it, undef for what is no reference: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# REFADDR WAS NOT LOWERED ("Call builtin refaddr"): Test::Chalk's callers
# compare two of them with is/isnt. The address is not perl's, so only
# what is the same across both may be printed: equal or not, defined or not.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $case (
    [ q{use Scalar::Util (); my $r = []; my $s = $r; my $t = []; print Scalar::Util::refaddr($r) == Scalar::Util::refaddr($s) ? "same" : "diff", " ", Scalar::Util::refaddr($r) == Scalar::Util::refaddr($t) ? "same" : "diff", "\n";},
        'two references to one array, and another array' ],
    [ q{use Scalar::Util qw(refaddr); my $h = {}; my $c = sub { 1 }; my $x = 1; print join(" ", map { refaddr($_) == refaddr($_) ? "eq" : "ne" } $h, $c, \$x), "\n";},
        'a hash, a sub, a scalar' ],
    [ q{use Scalar::Util qw(refaddr); my $n = 5; my $t = "s"; print defined refaddr($n) ? "d" : "u", defined refaddr($t) ? "d" : "u", defined refaddr(undef) ? "d" : "u", defined refaddr([]) ? "d" : "u", "\n";},
        'no reference: undef' ],
    [ q{use Scalar::Util qw(refaddr); my $o = bless {}, "K"; my $p = $o; print refaddr($o) == refaddr($p) ? "same" : "diff", " ", refaddr($o) == 0+$o ? "num" : "other", "\n";},
        'an object: its address, as a number of it' ],
) {
    my ( $src, $what ) = @$case;
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "$what: perl's output" ) or diag "$v $why";
}

done_testing;
