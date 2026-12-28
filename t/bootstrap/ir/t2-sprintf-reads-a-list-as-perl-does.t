# ABOUTME: sprintf and printf of a list beside a later argument that changes what it lists: the elements that
# ABOUTME: were there when perl pushed them, their values read when the call runs -- perl's answer, or refused by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src";
    close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    # (a push adds an element the list never held)
    'my $r = [1, 2]; sub c { push @$r, 9; "c" } print sprintf("%s-%s-%s", @$r, c()), "\n";',
    'my $r = [1, 2]; sub c { push @$r, 9; "c" } printf "%s-%s-%s\n", @$r, c();',
    'our @a = (1, 2); sub c { push @a, 9; "c" } printf "%s-%s-%s\n", @a, c();',
    'my $r = [1, 2]; my $c = 1; sub c { push @$r, 9; "c" } print sprintf("%s-%s-%s", ($c ? @$r : ()), c()), "\n";',
    'my $r = [1, 2]; print sprintf("%s-%s-%s", @$r, push( @$r, 9 )), "\n";',
    'my %h = (a => 1); sub c { $h{a} = 9; "c" } print sprintf("%s|%s", (values %h), c()), "\n";',
    'my $x = 1; my $z; sub c { $x = 9; "c" } print sprintf("%s|%s", ($z // $x), c()), "\n";',
    'my $x = 1; sub c { $x = 9; "c" } print sprintf("%s|%s", ++$x, c()), "\n";',
    # (perl makes the array of an undef one, and dies of a string)
    'no warnings; my %h; print sprintf("%s|%s", "x", @{ $h{k} }), ref $h{k}, "\n";',
    'my $u = "str"; eval { my $q = sprintf("%s", @$u); 1 } or print $@;',
    # (nothing later changes it)
    'my $r = [1, 2]; sub c { "c" } print sprintf("%s-%s-%s", @$r, c()), "\n";',
    'my @x = (2, 1); print sprintf("%s|%s", sort @x), "\n";',
) {
    is( verdict($src)->{verdict}, 'SAME', "perl's answer: $src" );
}
for my $src (
    'my @x = (1, 2); sub c { $x[0] = 9; "c" } print sprintf("%s|%s", (reverse @x), c()), "\n";',
    'my $x = 1; my $z = 0; sub c { $x = 9; "c" } print sprintf("%s|%s", ($z ? 0 : $x), c()), "\n";',
    'my @x = (1, 2); sub c { push( @x, 9 ); "c" } print sprintf("%s|%s", $#x, c()), "\n";',
    'my %h = (a => 1); sub c { $h{a} = 9; "c" } printf "%s|%s\n", (values %h), c();',
) {
    like( verdict($src)->{verdict}, qr/\A(?:SAME|REFUSED)\z/, "perl's answer, or refused by name: $src" );
}

done_testing;
