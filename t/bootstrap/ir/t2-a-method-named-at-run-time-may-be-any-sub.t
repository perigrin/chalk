# ABOUTME: `$o->$m(...)` may run any sub: one it may reach takes its arguments as the caller's own
# ABOUTME: variables (a store before `$_[1]` is read is seen), and a tail call of it hands on its list.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{my $x = 1; my $M = "g"; sub g { $x = 9; $_[1] } sub f { main->$M($x) } print f(0), "\n";},
    q{our $x = 1; my $M = "g"; sub g { $x = 9; my ($o, $y) = @_; $y } print scalar(main->$M($x)), "\n";},
    q{my $M = "g"; sub g { (1, 2) } sub f { main->$M() } print join("-", f()), "\n"; my $s = f(); print "$s\n";},
    # (in a choice, beside a later item: B::SoN's list of the variable itself)
    q{my %f = (go => sub { 7 }); my $k = $f{go}; my $x = 1; my $M = "g"; sub g { $x = 9; $_[1] } sub f { my $z = shift; main->$M(($z ? 0 : $x), $k->()) } print f(0), "\n";},
    q{my %f = (go => sub { 7 }); my $k = $f{go}; my $x = 1; sub g { $x = 9; $_[1] } sub f { my $z = shift; main->g(($z ? [] : $x), $k->()) } print f(0), "\n";},
) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
