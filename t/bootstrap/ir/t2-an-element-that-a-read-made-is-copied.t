# ABOUTME: A read through an element of an array makes the element, and a copy of the array made after it has it.
# ABOUTME: B::SoN gave the copy the items that the array was written with.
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

same q{a read through it} => <<'EOP';
my @a = (1); my $v = $a[2]{k}; my @c = ( @a, 'z' ); my ( $p, $q, $r, $end ) = ( @a, 'z' );
say scalar(@c), ' ', join ' ', map { defined $_ ? ref $_ || $_ : 'undef' } @c, $q, $r, $end;
EOP
same q{a slice through it} => <<'EOP';
my @a = (1); my @x = @{ $a[2] }{'k', 'j'}; my @c = ( @a, 'z' ); my ( $p, $q, $r, $end ) = ( @a, 'z' );
say scalar(@c), ' ', join ' ', map { defined $_ ? ref $_ || $_ : 'undef' } @c, $q, $r, $end;
EOP
same q{a foreach over an element of it} => <<'EOP';
my @a = (1); for my $x ( $a[2]{k} ) { } my @c = ( @a, 'z' ); my ( $p, $q, $r, $end ) = ( @a, 'z' );
say scalar(@c), ' ', join ' ', map { defined $_ ? ref $_ || $_ : 'undef' } @c, $q, $r, $end;
EOP
same q{a foreach that makes it} => <<'EOP';
my @a = (1); for my $x ( $a[2] ) { } my @c = ( @a, 'z' ); my ( $p, $q, $r, $end ) = ( @a, 'z' );
say scalar(@c), ' ', join ' ', map { defined $_ ? ref $_ || $_ : 'undef' } @c, $q, $r, $end;
EOP
done_testing;
