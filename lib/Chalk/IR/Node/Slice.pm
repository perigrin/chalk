# ABOUTME: Slice operation node in the Chalk IR.
# ABOUTME: Aggregate data node taking a container and index list, producing a slice.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Node::Aggregate;

class Chalk::IR::Node::Slice :isa(Chalk::IR::Node::Aggregate) {
    method operation() { 'Slice' }
    method staleness_kind() { 'transparent' }
    sub identity_kind ($) { 'hash_consed' }

    # 'array' or 'hash' (B::SoN's kind): which aggregate the slice indexes.
    field $kind :reader = undef;

    method set_kind($k) {
        $kind = $k;
        return;
    }

    # A LIST SLICE, `(LIST)[i]` (B::SoN's index_count): its first that many
    # inputs are the indices, the rest the list.
    field $index_count :reader = undef;

    method set_index_count($n) {
        $index_count = $n;
        return;
    }

    # A SLICE A LOOP ALIASES (B::SoN's vivify): each element it names is
    # made to exist where it stands -- a store.
    field $vivify :reader = false;

    method set_vivify($v) {
        $vivify = $v ? true : false;
        return;
    }
}
