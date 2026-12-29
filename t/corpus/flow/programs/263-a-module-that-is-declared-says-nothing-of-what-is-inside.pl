# a module that is declared says nothing of what is inside
use v5.44;
use JSON::PP;
my $data = decode_json('{"name":"ann"}');
my $name = $data->{name};
#: $name  Scalar
