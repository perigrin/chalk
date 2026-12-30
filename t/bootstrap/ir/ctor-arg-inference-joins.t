# ABOUTME: A :param field's type is of what EVERY construction site gives it, not the first,
# ABOUTME: so the order that the sites are written in changes nothing.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of);
use Chalk::IR::Loader;

my $CLASS = q{use feature 'class'; no warnings 'experimental::class'; class Holder { field $v :param; method get { return $v } } };

# field_read(@values) -> the type of the field's read in a program that makes an object with each.
sub field_read (@values) {
    my $graphs = Chalk::IR::Loader->load( wire_of( $CLASS . join ' ', map { "print Holder->new( v => $_ )->get;" } @values ) );
    my ($read) = grep { $_->operation eq 'FieldAccess' } $graphs->{'Holder::get'}->nodes->@*;
    return $read->stamp_name;
}

is field_read( '42', '"hello"' ), 'Str',        'a whole number, then text: text';
is field_read( '"hello"', '42' ), 'Str',        'the other way round: the same';
is field_read('42'),              'Int',        'one site: what it gives';
is field_read( '42', 'undef' ),   'Maybe[Int]', 'undef counts as well';

done_testing;
