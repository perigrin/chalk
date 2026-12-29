# a field has what is given under its name
use v5.44;
use experimental 'class';
class Box {
    field $size :param :reader;
    field $name :param(called) :reader;
    field $twice :reader = $size;
}
my $box = Box->new( called => 'red', size => 1, size => [] );
my $size = $box->size;
#: $size  ArrayRef
my $name = $box->name;
#: $name  Str
my $twice = $box->twice;
#: $twice  ArrayRef
