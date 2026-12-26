# ABOUTME: A type is one object: over every pair of names, its subtype, join and meet are the
# ABOUTME: expected ones, and it freezes to what it is made from and thaws to itself.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Types;
use Chalk::MOP::Type;

my $T = 'Chalk::MOP::Type';
my @names = Chalk::Test::Types::names();
is( scalar @names, 51, 'the names of the lattice' );

my @wrong;
for my $row ( Chalk::Test::Types::table() ) {
    my ( $l, $r, $below, $join, $meet ) = @$row;
    my ( $L, $R ) = map { $T->named($_) } $l, $r;
    push @wrong, "$l <: $r"                         if ( $L->is_subtype($R) ? 1 : 0 ) != $below;
    push @wrong, "$l join $r: " . $L->join($R)->name if $L->join($R) != $T->named($join);
    push @wrong, "$l meet $r: " . $L->meet($R)->name if $L->meet($R) != $T->named($meet);
}
is( "@wrong[0 .. ($#wrong > 9 ? 9 : $#wrong)]", '', 'every pair: the subtype, the join and the meet' );
is( join( ' ', grep { $T->named($_)->name ne $_ } @names ), '', 'each answers its name' );

ok( $T->named('Int') == $T->named('Int'), 'one object a type' );
ok( $T->named('Int')->maybe == $T->named('Maybe[Int]'), 'and one a union' );
is( $T->named('Int')->parent->name, 'Num', "a type's parent" );
is( join( ' ', map { $_->name } $T->named('Maybe[Int]')->members->@* ), 'Int Undef', 'a Maybe is a union of two' );

for my $no ( 'Slot', 'Maybe[Slot]', 'Maybe[Scalar]', 'Maybe[None]', 'Maybe[Maybe[Int]]', '' ) {
    ok( !eval { $T->named($no); 1 } && $@ =~ /\AUnknown type: \Q$no\E/, "no type is named '$no'" );
}

for my $name (@names) {
    my $t = $T->named($name);
    push @wrong, $name if ref($t)->THAW( 'Sereal', $t->FREEZE('Sereal') ) != $t;
}
is( "@wrong", '', 'each thaws from what it freezes to, to itself' );
is( join( ' ', map { $_ ? 1 : 0 } $T->named('Int')->is('Int'), $T->named('Int')->is(qw(Str Int)), $T->named('Int')->is('Num'), $T->named('Maybe[Int]')->is('Int') ), '1 1 0 0', 'is: by name, and nothing below or above' );

done_testing;
