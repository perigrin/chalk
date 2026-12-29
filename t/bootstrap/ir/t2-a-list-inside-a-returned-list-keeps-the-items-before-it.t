# ABOUTME: `return (3, (($x, $y) = (7, 8), 9))` returned 7 8 9: the inner list, an op of its own, hid the 3.
# ABOUTME: And a returned list whose last item is `()` is undef to a scalar caller, not the item before it.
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

same( $_, "my \$x = 1; my \$y = 5; my \@l = (4, 5, 6); sub r { $_ } my \@r = r(); print qq{\@r|\$x \$y|}; my \$n = r(); print defined \$n ? \$n : 'u', qq{\\n};" ) for (
    'return (3, (($x, $y) = (7, 8), 9))',
    '(3, (($x, $y) = (7, 8), 9))',
    'return ($x, (($x, $y) = ($y, $x), $x))',
    'return (3, (2, (($x, $y) = (7, 8), 9)), 11) if $x; 2',
    'return (3, ($x, $y, (($x, $y) = (7, 8))), 4)',
    'return (3, (($x, $y) = (7, 8), @l))',
    'return (3, ())',
    'return (3, 4, ()) if $x; 2',
    '(3, ())',
    'return (3, (($x, $y) = (7, 8), ()))',
    'return (@l, ())',
);

done_testing;
