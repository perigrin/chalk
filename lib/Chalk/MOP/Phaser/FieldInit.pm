# ABOUTME: Compile-time metaobject for a field's default as code: run on the object being built,
# ABOUTME: with the fields before it set (perl's initfields), in the field's context.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::MOP::Phaser;

class Chalk::MOP::Phaser::FieldInit :isa(Chalk::MOP::Phaser) {
    # 'scalar' for a $ field; 'list' for an @ or % field (its default is a
    # list). undef where the wire does not say (K::new calls it in its context).
    field $context :param :reader = undef;
}

1;
