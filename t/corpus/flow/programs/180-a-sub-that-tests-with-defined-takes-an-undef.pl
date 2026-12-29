# a sub that tests with `defined` takes an undef
use v5.44;
sub next_id ($id) {
    #: $id  Undef | Int
    return 0 unless defined $id;
    return $id + 1;
}
next_id(undef);
next_id(1);
