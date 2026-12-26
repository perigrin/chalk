# ABOUTME: A type is one object: over every pair of names, its subtype, join and meet are the
# ABOUTME: type library's, and it freezes to what it is made from and thaws to itself.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Grammar::Perl::TypeLibrary;
use Chalk::MOP::Type;

my $T = 'Chalk::MOP::Type';
my @names = sort keys Chalk::Grammar::Perl::TypeLibrary::lattice_parents()->%*;
is( scalar @names, 28, 'the names of the lattice' );
push @names, grep { Chalk::Grammar::Perl::TypeLibrary::is_lattice_type($_) } map { "Maybe[$_]" } @names;

my @wrong;
for my $l (@names) {
    for my $r (@names) {
        my ( $L, $R ) = map { $T->named($_) } $l, $r;
        push @wrong, "$l <: $r" if $L->is_subtype($R) ne Chalk::Grammar::Perl::TypeLibrary::is_subtype( $l, $r );
        push @wrong, "$l join $r: " . $L->join($R)->name if $L->join($R) != $T->named( Chalk::Grammar::Perl::TypeLibrary::join_types( $l, $r ) );
        push @wrong, "$l meet $r: " . $L->meet($R)->name if $L->meet($R) != $T->named( Chalk::Grammar::Perl::TypeLibrary::meet_types( $l, $r ) );
    }
}
is( "@wrong[0 .. ($#wrong > 9 ? 9 : $#wrong)]", '', 'every pair of ' . @names . ' names: the subtype, the join and the meet' );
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
