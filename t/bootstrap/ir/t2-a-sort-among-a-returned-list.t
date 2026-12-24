# ABOUTME: `return ( $n, sort ... )`: the sorted list for a list, and undef (what perl's sort pushes there) for one
# ABOUTME: value.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{last, of keys} );
use v5.42; sub f (@a) { my %k = map { ($_ => 1) } @a; return (@a > 2 ? 1 : 0, sort keys %k) } my ($w, @k) = f(3, 1, 2); print "$w @k\n"; my @l = f("b", "a"); print "@l\n";
EOP

same( <<'EOP', q{last, numeric and descending} );
use v5.42; sub f (@a) { return ("n", sort { $b <=> $a } @a) } my @l = f(3, 1, 2); print "@l\n"; print join(",", f(1, 5)), "\n";
EOP

same( <<'EOP', q{first} );
use v5.42; sub f (@a) { return (sort(@a), "z") } my @l = f(3, 1, 2); print "@l\n"; my $s = f(1); print "$s\n";
EOP

same( <<'EOP', q{last, called for one value} );
use v5.42; sub f (@a) { return ("z", sort @a) } my @l = f(3, 1, 2); print "@l\n"; my $s = f(1); print defined $s ? "d" : "u", "\n";
EOP

done_testing;
