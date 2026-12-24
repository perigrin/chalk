# ABOUTME: `for ($h{a}, $x) { g() }`, g storing $h{a} and then reading `$_`: $_ is the element
# ABOUTME: itself, so g reads what it stored, and not a copy made as the pass began.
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

same( <<'EOP', q{listed hash elements, stored by a code value} );
my %h = (a => 1, b => 2); my @r; sub g { push @r, $_ * 2 } my %f = (go => sub { $h{a} = 6; 7 }); my $f = $f{go}; for ($h{a}, $h{b}) { $f->(); g() } print "@r\n";
EOP

same( <<'EOP', q{listed hash elements, stored by the callee} );
my %h = (a => 1, b => 2); my @r; sub g { $h{a} = 6; push @r, $_ * 2 } for ($h{a}, $h{b}) { g() } print "@r\n";
EOP

same( <<'EOP', q{listed array elements} );
my @h = (1, 2); my @r; sub g { $h[0] = 6; push @r, $_ * 2 } for ($h[0], $h[1]) { g() } print "@r\n";
EOP

same( <<'EOP', q{listed variables} );
my ($x, $y) = (1, 2); my @r; sub g { $x = 6; push @r, $_ * 2 } for ($x, $y) { g() } print "@r\n";
EOP

same( <<'EOP', q{a mix of them} );
my ($x, $y) = (1, 2); my @r; my %h = (a => 3); sub g { $x = 6; $h{a} = 5; push @r, $_ * 2 } for ($x, $h{a}, $y) { g() } print "@r\n";
EOP

same( <<'EOP', q{an array and a slice} );
my @h = (1, 2); my @r; sub g { $h[1] = 6; push @r, $_ * 2 } for (@h) { g() } for (@h[0, 1]) { $h[0]++; g() } print "@r\n";
EOP

done_testing;
