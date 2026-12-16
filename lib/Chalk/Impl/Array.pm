# ABOUTME: A plain array's metaobject: its elements, answering perl's array protocol. The metaclass
# ABOUTME: of every array B::SoN names `Array`; a target may lower it to its own array code.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::Array {
    field @element;

    method FETCH ($i) { return $element[$i] }

    method STORE ($i, $v) { $element[$i] = $v; return }

    method FETCHSIZE () { return scalar @element }

    method STORESIZE ($n) { $#element = $n - 1; return }

    method EXTEND ($n) { return }

    method EXISTS ($i) { return exists $element[$i] }

    method DELETE ($i) { return delete $element[$i] }

    method CLEAR () { @element = (); return }

    method PUSH (@v) { push @element, @v; return scalar @element }

    method POP () { return pop @element }

    method SHIFT () { return shift @element }

    method UNSHIFT (@v) { unshift @element, @v; return scalar @element }

    method SPLICE ($at, $n, @v) { return splice @element, $at, $n, @v }
}

1;
