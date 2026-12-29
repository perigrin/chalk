# an array or a hash may be a field
use v5.44;
use experimental 'class';
class Box {
    field @list = ( [] );
    field %named = ( a => {} );
    method first { return $list[0] }
    method named { return $named{a} }
}
my $box = Box->new;
my $first = $box->first;
#~ $first  ArrayRef | Undef
my $named = $box->named;
#~ $named  HashRef | Undef
