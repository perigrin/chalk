# ABOUTME: `||=`, `&&=` and `//=` store their target. B::SoN's table of what code stores had no row for them,
# ABOUTME: so an alias of that target was read before the store: `for my $e ($x) { $x ||= 9; print $e }` printed 0.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

same 'a my, by ||='            => 'my $x = 0; for my $e ($x) { $x ||= 9; print "$e\n" } print "$x\n";';
same 'a my, by //='            => 'my $x; for my $e ($x) { $x //= 9; print $e // "u", "\n" }';
same 'a my, by &&='            => 'my $x = 1; for my $e ($x) { $x &&= 8; print "$e\n" }';
same 'one after the other'     => 'my $x = 1; for my $e ($x) { $x ||= 9; $x &&= 8; print $e // "u", "\n" }';
same 'a package scalar'        => 'our $p = 0; for my $e ($p) { $p ||= 9; print "$e\n" }';
same 'a hash element'          => 'my %h = (a => 0); for my $e ($h{a}) { $h{a} ||= 9; print "$e\n" }';
same 'an array element'        => 'my @a = (0); for my $e ($a[0]) { $a[0] ||= 9; print "$e\n" }';
same 'nothing stored'          => 'my $x = 3; for my $e ($x) { $x ||= 9; print "$e\n" }';
same 'in a sub the loop calls' => 'our $g = 0; sub s1 { $g ||= 5; 1 } for my $e ($g) { s1(); print "$e\n" }';
same 'in a sub a map calls'    => 'our $g = 0; sub s1 { $g ||= 5; 1 } my @m = map { s1(); $_ } $g; print "@m\n";';
same 'a plain store there'     => 'our $g = 0; sub s1 { $g = 5; 1 } my @m = map { s1(); $_ } $g; print "@m\n"; $g = 0; @m = grep { s1(); $_ } $g, 2; print "@m\n";';
same 'an s/// there'           => 'our $g = "0"; sub s1 { $g =~ s/0/5/; 1 } my @m = map { s1(); $_ } $g; print "@m\n"; my $x = "0"; sub s2 { $x =~ s/0/5/; 1 } @m = map { s2(); $_ } $x; print "@m\n";';
same 'a chomp there'           => 'our $g = "a\n"; sub s1 { chomp $g; 1 } my @m = map { s1(); $_ } $g; print "@m|\n";';
same 'a file my, in a sub'     => 'my $g; sub s1 { $g //= 5; 1 } for my $e ($g) { s1(); print "$e\n" }';
same 'read before and after'   => 'our $g = 0; sub s1 { $g ||= 5; 1 } sub t { my $k = $g; s1(); return "$k$g" } print t(), "\n";';
same 'another variable'        => 'my ($x, $y) = (1, 0); for my $e ($x) { $y ||= 9; print "$e$y\n" }';
done_testing;
