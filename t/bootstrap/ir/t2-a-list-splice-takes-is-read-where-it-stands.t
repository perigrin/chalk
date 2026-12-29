# ABOUTME: `splice(@t, 1, 0, @$r, c())`, where c pushes onto @$r, puts in @$r as it was before the call -- as push does.
# ABOUTME: It was read when the splice ran, with what c added.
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

my $p = 'my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (0, 5); ';
same 'an array through a reference' => $p . 'splice(@t, 1, 0, @$r, c()); print "@t\n";';
same 'two of them'                 => $p . 'splice(@t, 1, 1, @$r, c(), @$r, c(), @$r); print "@t\n";';
same 'its value used'              => $p . 'my @g = splice(@t, 0, 2, @$r, c()); print "@t|@g\n";';
same 'an array as its length'      => $p . 'splice(@t, 0, @$r, c()); print "@t\n";';
same 'nothing changes it'          => $p . 'splice(@t, 1, 0, @$r, 7); print "@t\n";';
same 'a package array'             => 'our @r = (1, 2); sub c { push @r, 9; "c" } my @t = (0); splice(@t, 1, 0, @r, c()); print "@t\n";';
done_testing;
