# ABOUTME: A plain hash's metaobject: its pairs, answering perl's hash protocol. The metaclass of
# ABOUTME: every hash B::SoN names `Hash`; a target may lower it to its own hash code.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::Hash {
    field %pair;
    field @pending;   # the keys an iteration has still to give

    method FETCH ($k) { return $pair{$k} }

    method STORE ($k, $v) { $pair{$k} = $v; return }

    method EXISTS ($k) { return exists $pair{$k} }

    method DELETE ($k) { return delete $pair{$k} }

    method CLEAR () { %pair = (); @pending = (); return }

    method FIRSTKEY () { @pending = keys %pair; return shift @pending }

    method NEXTKEY ($last) { return shift @pending }

    method SCALAR () { return scalar %pair }
}

1;
