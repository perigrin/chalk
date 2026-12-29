# a tied array is no array
use v5.44;
package Ties { sub TIEARRAY { bless [] } sub FETCHSIZE { 0 } }
use Scalar::Util 'reftype';
my $r = [];
tie @$r, 'Ties';
if (reftype($r) eq 'ARRAY') {
    #: $r  Ref
}
