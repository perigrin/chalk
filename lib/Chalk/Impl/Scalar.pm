# ABOUTME: A plain scalar's metaobject: what it holds, undef until stored. The metaclass of every
# ABOUTME: scalar B::SoN names `Scalar`; a target may lower it to a plain load and store.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::Scalar {
    field $value;

    method FETCH () { return $value }

    method STORE ($v) { $value = $v; return }
}

1;
