# ABOUTME: Chalk's decoder gives back the types of a Sereal document as Chalk's own type objects,
# ABOUTME: B::SoN's as well as Chalk's, and refuses an object of any other class by its name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::MOP::Type;
use Chalk::Sereal::Decoder;
use Sereal::Encoder;

sub encoded ($data) {
    return Sereal::Encoder->new( { protocol_version => 5, canonical => 1, no_shared_hashkeys => 1, freeze_callbacks => 1 } )->encode($data);
}
sub decoded ($bytes) { return Chalk::Sereal::Decoder->new->decode($bytes) }
sub refusal ($bytes) { return eval { decoded($bytes); 1 } ? 'none' : $@ }

# A stand-in for B::SoN's own class, whose tree is not loaded here, and a class that is no type.
package SoN::MOP::Type        { sub FREEZE ( $self, $s ) { return $self->{name} } }
package SoN::MOP::Type::Union { our @ISA = ('SoN::MOP::Type') }
package SoN::MOP::Type::Object { our @ISA = ('SoN::MOP::Type') }
package SoN::MOP::Type::Other { our @ISA = ('SoN::MOP::Type') }
package Foo                   { sub FREEZE ( $self, $s ) { return 1 } }

my ( $INT, $STR, $UNDEF, $MAYBE ) = map { Chalk::MOP::Type->named($_) } qw(Int Str Undef Maybe[Int]);

my $d = decoded( encoded( [ $INT, $INT, $MAYBE, { stamp => $STR, of => [ $MAYBE, $UNDEF ] }, $STR, 7 ] ) );
ok( $d->[0] == $INT && $d->[1] == $INT, 'one type twice is one object' );
ok( $d->[2] == $MAYBE, 'a union' );
ok( $d->[3]{stamp} == $STR && $d->[3]{of}[0] == $MAYBE && $d->[3]{of}[1] == $UNDEF && $d->[4] == $STR, 'types deep in the data, met again' );
is( $d->[5], 7, 'and what follows them is read' );

my ( $int, $maybe ) = ( bless( { name => 'Int' }, 'SoN::MOP::Type' ), bless( { name => 'Maybe[Int]' }, 'SoN::MOP::Type::Union' ) );
my $theirs = decoded( encoded( [ $int, $maybe, $int, $maybe ] ) );
ok( $theirs->[0] == $INT && $theirs->[1] == $MAYBE && $theirs->[2] == $INT && $theirs->[3] == $MAYBE, "B::SoN's types are Chalk's" );

my $foo = Chalk::MOP::Type->object( 'Foo', 'Base' );
my @of  = ( $foo, $foo->maybe, $foo->join( Chalk::MOP::Type->object( 'Bar', 'Base' ) ) );
my $o   = decoded( encoded( [ @of, { stamp => $foo }, @of ] ) );
ok( $o->[$_] == $of[$_] && $o->[ $_ + 4 ] == $of[$_], $of[$_]->name . ', met twice' ) for 0 .. 2;
ok( $o->[3]{stamp} == $foo && $o->[0]->is_subtype( Chalk::MOP::Type->object('Base') ), 'with what it inherits from' );
ok( decoded( encoded( [ bless { name => 'Object Foo Base' }, 'SoN::MOP::Type::Object' ] ) )->[0] == $foo, "B::SoN's is Chalk's" );

like( refusal( encoded( [ bless { name => 'Int' }, 'SoN::MOP::Type::Other' ] ) ), qr/an object of class SoN::MOP::Type::Other, which is no type/, 'a type of no kind known: refused' );
like( refusal( encoded( [ bless {}, 'Foo' ] ) ), qr/an object of class Foo, which is no type/, 'another class: refused' );
like( refusal( encoded( [ bless { name => 'Bogus' }, 'SoN::MOP::Type' ] ) ), qr/Unknown type: Bogus/, 'a type there is not: refused' );
my $shared = [1];
like( refusal( encoded( [ $shared, $shared ] ) ), qr{a reference back \(REFP\) to what is no type}, 'any other thing met twice: refused' );
my $cut = encoded( [$INT] );
like( refusal( substr $cut, 0, length($cut) - 2 ), qr/truncated/, 'a document cut short inside a type: refused' );

done_testing;
