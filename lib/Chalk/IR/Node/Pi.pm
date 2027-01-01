# ABOUTME: The same value, read where a test has proved something of it (Chalk::IR::Transform::Pi makes them).
# ABOUTME: Its value is its input's. It is a memory as well, the one before it: a read by way of it is one in that arm.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::Pi :isa(Chalk::IR::Value) {
    # What was asked of the value, by the names of Chalk::Grammar::Perl::TypeLibrary's proves; whether it holds
    # here; the node of the name that it was compared with (`ref $x eq 'ARRAY'`), or undef.
    field $test    :param :reader;
    field $holds   :param :reader;
    field $against :param :reader = undef;

    # For the test `given`, of a variable: the list assignment that gave it a value of what a match gives. The match
    # matched here.
    field $given   :param :reader = undef;

    # For the test `came by`, of a merge: the number of the way in that control took there.
    field $way     :param :reader = undef;

    # The Proj of the arm that it is in; undef for one in an arm of a choice, that is a value.
    field $arm     :param :reader = undef;
    method operation() { 'Pi' }
    method staleness_kind() { 'transparent' }
}
