# ABOUTME: What perl gives every class: import and unimport that do nothing, and `isa` that is true of the kind of
# ABOUTME: reference an object is (`isa HASH`). A bless into undef or '' is into main. T2 had another answer to each.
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

same 'import and unimport' => <<'EOP';
package Dog { sub bark { 1 } }
package Cat { sub import { say 'cat'; 5 } }
package main;
Dog->import; my @l = Dog->import; say scalar @l; my $s = Dog->unimport; say defined $s ? "[$s]" : 'undef';
Cat->import; say Cat->can('import')->('Cat'); my $m = 'import'; Dog->$m; Nope->import;
my $c = Dog->can('import'); say ref $c; my @r = $c->('Dog'); say scalar @r;
say $_->can('import') ? 'can' : 'no', $_->can('unimport') ? 'can' : 'no', $_->can('meow') ? 'can' : 'no' for 'Dog', 'Nope';
my $u = eval { Dog->meow; 1 }; say $u // 'died';
EOP
same 'isa, of the kind of reference' => <<'EOP';
my $o = bless {}, 'Dog'; my $l = bless [], 'Dog'; my $p = {}; my $x = 1; my $q = bless \$x, 'Dog'; my $f = bless sub { 1 }, 'Dog';
say join ' ', map { $_ ? 1 : 0 } $o isa HASH, $o isa ARRAY, $o isa Dog, $l isa ARRAY, $l isa HASH, $p isa HASH, $q isa SCALAR, $f isa CODE;
my $c = $ARGV[0] // 'HASH'; say $o isa $c ? 'hash' : 'no';
say $o->isa('HASH') ? 1 : 0, $l->isa('HASH') ? 1 : 0, $o->DOES('HASH') ? 1 : 0, Dog->isa('HASH') ? 1 : 0, $q->isa('SCALAR') ? 1 : 0;
my $k = 'no'; if ( $o isa HASH ) { $k = $o } say ref $k;
EOP
same 'a bless into no name' => <<'EOP';
no warnings;
my $r = []; bless $r, $ARGV[0]; say ref $r; my $s = {}; bless $s, ''; say ref $s; say ref bless [], 'Dog';
my $e = $ARGV[0] // ''; say ref bless {}, $e;
EOP
same 'an object of a native class' => <<'EOP';
use feature 'class'; no warnings 'experimental::class';
class P { field $x = 1; } my $o = P->new;
say builtin::reftype($o), ' ', join ' ', map { $_ ? 1 : 0 } $o isa P, $o isa HASH, $o isa OBJECT, "$o" =~ /\AP=OBJECT\(0x/, $o->isa('OBJECT');
say builtin::reftype( bless {}, 'Q' );
EOP
done_testing;
