# ABOUTME: `for $v (grep { $_ > 1 } @a) { $v *= 2 }`, $v a package variable, stores into @a. B::SoN took the iterator
# ABOUTME: for $_ and saw no store through it.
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

my $p = 'our $v = 9; my @a = (3, 1, 2); ';
same 'over a grep'       => $p . 'for $v (grep { $_ > 1 } @a) { $v *= 2 } print "@a $v\n";';
same 'over a sort'       => $p . 'for $v (sort @a) { $v *= 2 } print "@a $v\n";';
same 'over an array'     => $p . 'for $v (@a) { $v *= 2 } print "@a $v\n";';
same 'over a hash\'s values' => $p . 'my %h = (a => 1); for $v (values %h) { $v .= "k" } print "$h{a} $v\n";';
same 'a store to $_ in it' => $p . 'for $v (@a) { $_ = 4; print "$v$_ " } print "@a\n";';
same 'a store to $_ over a grep' => $p . 'for $v (grep { $_ > 1 } @a) { $_ = 4; print "$v$_ " } print "@a\n";';
done_testing;
