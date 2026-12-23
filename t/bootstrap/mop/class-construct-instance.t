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
    method init_fields ($k)         { push @steps, 'init fields ' . $k->name }
    method refuse ($why)            { die "refused: $why\n" }
}

sub init () { Chalk::MOP::Phaser::FieldInit->new }

sub steps ($cls) {
    my $r = Recorder->new;
    $cls->construct_instance($r);
    return [ $r->steps ];
}
sub setup ($cls) { my $r = Recorder->new; $cls->initialize_fields($r); return [ $r->steps ] }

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
    'init fields K', 'adjust Base 0', 'adjust K 0', 'adjust K 1', 'no other params',
], 'every field set, then each ADJUST from the root class; extras checked last (as SoN::MOP)';

is_deeply setup($k), [ 'init fields Base', 'param-or-init $a', 'init $b', 'empty @l' ],
    'a class sets its parent\'s fields, then its own';
is_deeply setup($base), [ 'param-or-die $id' ], 'a root class sets its own';

my $u = $mop->declare_class('U', is_class => true);
$u->declare_field('$x', sigil => '$', default_unmodeled => true);
like dies { setup($u) }, qr/refused: .*not model/, 'a default the producer does not model: refused';

my $o = $mop->declare_class('O', is_class => true, parent_name => 'Nowhere');
like dies { steps($o) }, qr/refused: .*:isa/, 'an :isa of a class not here: refused';

ok $k->is_feature_class, 'a class of the class feature knows it';
ok !$mop->declare_class('P')->is_feature_class, 'a plain package is not one';

done_testing;
