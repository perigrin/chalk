# ABOUTME: `$_ ||= 5`, `&&=` and `//=` in a foreach, map or grep write the element they alias: the write was lost
# ABOUTME: where nothing else in the body wrote $_, a silent wrong answer.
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

same '||= in a for'           => 'my @a = (0, 2); for (@a) { $_ ||= 5 } print "@a\n";';
same '//= in a for'           => 'my @a = (undef, 2); for (@a) { $_ //= 5 } print "@a\n";';
same '&&= in a for'           => 'my @a = (1, 0); for (@a) { $_ &&= 5 } print "@a\n";';
same 'a postfix for'          => 'my @a = (0, 2); $_ ||= 5 for @a; print "@a\n";';
same 'its value, and a read'  => 'my @a = (0, 2); for (@a) { my $y = ($_ ||= 5); print "$y$_;" } print "@a\n";';
same 'over scalars'           => 'my ($p, $q) = (0, 2); for ($p, $q) { $_ ||= 5 } print "$p $q\n";';
same 'over a hash\'s values'  => 'my %h = (a => 0, b => 2); for (values %h) { $_ ||= 5 } print "$h{a}$h{b}\n";';
same 'over a list and an array' => 'my ($p, @a) = (0, 0, 2); for ($p, @a) { $_ ||= 5 } print "$p @a\n";';
same 'over elements not there' => 'our @a = (1); for ($a[0], $a[2]) { $_ //= 7 } print scalar(@a), $a[2], "\n";';
same 'in a map'               => 'my @a = (0, 2); my @b = map { $_ ||= 5; $_ } @a; print "@a @b\n";';
same 'in a grep'              => 'my @a = (0, 2); my $n = grep { $_ ||= 5 } @a; print "$n @a\n";';
same 'over @_'                => 'sub g { for (@_) { $_ ||= 5 } } my ($p, $q) = (0, 2); g($p, $q); print "$p $q\n";';
same 'a string made there'    => 'my @a = ("", "b"); my $n = "x" . time; for (@a) { $_ ||= "$n" } print length($a[0]) > 5 ? "y" : "n", $a[1], "\n";';
done_testing;
