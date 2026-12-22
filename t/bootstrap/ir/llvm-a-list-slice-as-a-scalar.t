# ABOUTME: A list slice in scalar context, `(LIST)[i]`, is the element at its
# ABOUTME: last index, undef past either end: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# A LIST SLICE WAS NOT LOWERED ("a slice taken as a scalar"): chalk's tests
# pass one to is(), whose `$` prototype takes it in scalar context --
# `is(($cls->methods)[0], $m, ...)`. In a list it stays refused.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $case (
    [ q{my $x = ("a", "b", "c")[1]; print "$x\n";}, 'SAME', 'a literal list, one index' ],
    [ q{my $i = @ARGV ? 0 : -1; my $x = ("a", "b", "c")[$i]; print "$x\n";}, 'SAME', 'an index from the end, known at run time' ],
    [ q{my $i = @ARGV + 5; my $x = ("a", "b")[$i]; print defined $x ? "d\n" : "u\n";}, 'SAME', 'past the end: undef' ],
    [ q{my $x = ("a", "b", "c")[0, 2]; print "$x\n";}, 'SAME', 'two indices: the last' ],
    [ q{sub l { return (7, 8, 9) } my $x = (l())[1]; print "$x\n";}, 'SAME', 'a sub\'s list' ],
    [ q{sub e { return () } my $x = (e())[0]; print defined $x ? "d\n" : "u\n";}, 'SAME', 'an empty list: undef' ],
    [ q{sub f :prototype($$) { print "$_[0] $_[1]\n" } f(("a", 2)[0], "b");}, 'SAME', 'a $ prototype\'s argument' ],
    [ q{my @x = ("a", "b", "c")[1]; print "@x\n";}, 'SAME', 'in a list (t2-a-list-slice-in-a-list.t)' ],
) {
    my ( $src, $want, $what ) = @$case;
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, $want, $what ) or diag "$v $why";
}

done_testing;
