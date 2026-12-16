# ABOUTME: Chalk::MOP::Class->construct_instance is perl's construction protocol for a class of
# ABOUTME: the class feature: root class first, fields in order (param, else initializer), then ADJUST.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::MOP;
use Chalk::MOP::Phaser::FieldInit;

# A visitor that writes down each step; a refusal dies with its reason.
class Recorder {
    field @steps :reader;
    method field_param_or_init ($f) { push @steps, 'param-or-init ' . $f->name }
    method field_param_or_die ($f)  { push @steps, 'param-or-die ' . $f->name }
    method field_init ($f)          { push @steps, 'init ' . $f->name }
    method field_empty ($f)         { push @steps, 'empty ' . $f->name }
    method adjust ($blk, $i)        { push @steps, 'adjust ' . $blk->class->name . " $i" }
    method no_other_params ()       { push @steps, 'no other params' }
    method refuse ($why)            { die "refused: $why\n" }
}

sub init () { Chalk::MOP::Phaser::FieldInit->new }

sub steps ($cls) {
    my $r = Recorder->new;
    $cls->construct_instance($r);
    return [ $r->steps ];
}

my $mop = Chalk::MOP->new;
my $base = $mop->declare_class('Base', is_class => true);
$base->declare_field('$id', sigil => '$', param_name => 'id');
$base->declare_adjust;
my $k = $mop->declare_class('K', is_class => true, parent_name => 'Base');
$k->declare_field('$a', sigil => '$', param_name => 'a', has_default => true, initializer => init());
$k->declare_field('$b', sigil => '$', has_default => true, initializer => init());
$k->declare_field('@l', sigil => '@');
$k->declare_adjust;
$k->declare_adjust;

is_deeply steps($k), [
    'param-or-die $id', 'adjust Base 0',
    'param-or-init $a', 'init $b', 'empty @l', 'adjust K 0', 'adjust K 1',
    'no other params',
], 'root class first: its fields, then its ADJUST; extras checked last (as SoN::MOP)';

my $u = $mop->declare_class('U', is_class => true);
$u->declare_field('$x', sigil => '$', default_unmodeled => true);
like dies { steps($u) }, qr/refused: .*not model/, 'a default the producer does not model: refused';

my $o = $mop->declare_class('O', is_class => true, parent_name => 'Nowhere');
like dies { steps($o) }, qr/refused: .*:isa/, 'an :isa of a class not here: refused';

ok $k->is_feature_class, 'a class of the class feature knows it';
ok !$mop->declare_class('P')->is_feature_class, 'a plain package is not one';

done_testing;
