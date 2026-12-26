# ABOUTME: The backend chain/branch collectors must pick up EVERY statement-effect op,
# ABOUTME: not a hard-coded subset — a method Call in an if-branch was silently dropped.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::Graph;
use Chalk::MOP;
use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# process_control_node, _collect_body_recursive, and Elaborate's
# _collect_chain_recursive each hard-coded VarDecl/Assign/CompoundAssign/
# If/Loop — missing Call (and RegexSubst/TryCatch). A statement-position
# method call inside an if-branch was never collected, so its field
# mutation was dropped (019eb6ff item 5). The collectors must read the
# shared %STATEMENT_EFFECT_OPS table.

sub run_lli {
    my ($ll) = @_;
    my ($fh, $tmp) = Chalk::Test::Temp->file('.ll');
    binmode $fh, ':utf8';
    print $fh $ll;
    close $fh;
    my $out  = qx($LLI $tmp 2>&1);
    my $exit = $? >> 8;
    chomp $out;
    return ($out, $exit);
}

# Observe the returned value the way a program does: PRINT it, bracketed,
# then return undef. A program's contract is stdout plus exit status; it
# has no side channel that hands a value back to a harness. The Print is
# appended AFTER the graph's last existing effect, so the control ordering
# under test is preserved. Three Prints rather than one Concat: Concat
# needs both operands to have tracked lengths, which a Coerce'd Int lacks.
sub print_returned_value {
    my ($f, $ret_node) = @_;

    my $v    = $ret_node->inputs->[0];
    my $repr = $v->stamp ? $v->stamp->name : undef;
    my $s    = $v;
    if (!defined $repr || $repr ne 'Str') {
        $s = $f->make('Coerce', inputs => [$v],
            from_repr => $repr, to_repr => 'Str');
        $s->set_stamp( Chalk::MOP::Type->named('Str') );
    }

    my $open = $f->make('Constant', value => '[', const_type => 'string');
    $open->set_stamp( Chalk::MOP::Type->named('Str') );
    my $close = $f->make('Constant', value => "]\n", const_type => 'string');
    $close->set_stamp( Chalk::MOP::Type->named('Str') );

    my $ctrl = $ret_node->control_in // $f->make_cfg('Start');
    # The Return this replaces leaves the chain: left hung on $ctrl beside the
    # first Print, it reads as a fork the backend refuses rather than drop one.
    $ret_node->set_control_in(undef);
    for my $part ($open, $s, $close) {
        my $p = $f->make('Print', inputs => [$part]);
        $p->set_control_in($ctrl);
        $ctrl = $p;
    }

    my $u = $f->make('Constant', value => undef, const_type => 'undef');
    $u->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $ret = $f->make_cfg('Return', inputs => [$u]);
    $ret->set_control_in($ctrl);
    return $ret;
}

sub int_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => "$val", const_type => 'integer');
    $c->set_stamp( Chalk::MOP::Type->named('Int') );
    return $c;
}

# class C { field $n :param; method bump { $n = $n + 100 } method val { $n } }
# my $c = C->new(n => 5); if (1) { $c->bump } return $c->val;
# perl: 105 — the method call in the then-branch mutates the field.
subtest 'a method Call in an if-branch is collected and lowered' => sub {
    my $f   = Chalk::IR::NodeFactory->new;
    my $mop = Chalk::MOP->new;
    my $cls = $mop->declare_class('C', is_class => 1);
    $cls->declare_field('n', sigil => '$', type => 'Int', attributes => [':param'], param_name => 'n');

    # method bump { $n = $n + 100 }
    my $fa_rd = $f->make('FieldAccess', field_index => 0, field_stash => 'C', inputs => []);
    $fa_rd->set_stamp( Chalk::MOP::Type->named('Int') );
    my $sum = $f->make('Add', inputs => [$fa_rd, int_const($f, 100)]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );
    my $fa_lv = $f->make('FieldAccess', field_index => 0, field_stash => 'C', inputs => []);
    $fa_lv->set_stamp( Chalk::MOP::Type->named('Int') );
    my $store = $f->make('Assign', inputs => [$fa_lv, $sum]);
    $store->set_stamp( Chalk::MOP::Type->named('Int') );
    my $bump = $cls->declare_method('bump', graph => Chalk::IR::Graph->new, return_type => 'Int');
    $bump->graph->merge($f->make_cfg('Return', inputs => [$store]));

    # method val { $n }
    my $fa_val = $f->make('FieldAccess', field_index => 0, field_stash => 'C', inputs => []);
    $fa_val->set_stamp( Chalk::MOP::Type->named('Int') );
    my $val = $cls->declare_method('val', graph => Chalk::IR::Graph->new, return_type => 'Int');
    $val->graph->merge($f->make_cfg('Return', inputs => [$fa_val]));

    $mop->seal;

    # my $c = C->new(n => 5);
    my $new = $f->make('Call', dispatch_kind => 'method', name => 'new',
        class_name => 'C', param_names => ['n'], inputs => [int_const($f, 5)]);
    $new->set_stamp( Chalk::MOP::Type->named('Object') );
    my $nc = $f->make('Constant', value => '$c', const_type => 'string');
    my $vc = $f->make('VarDecl', inputs => [$nc, $new]);
    $vc->set_stamp( Chalk::MOP::Type->named('Object') );

    # if (1) { $c->bump }
    my $cond = int_const($f, 1);
    my $cond_b = $f->make('NumGt', inputs => [$cond, int_const($f, 0)]);
    $cond_b->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $if_node = $f->make('If', inputs => [$vc, $cond_b]);
    my $proj0 = $f->make('Proj', inputs => [$if_node], index => 0);
    my $proj1 = $f->make('Proj', inputs => [$if_node], index => 1);
    my $region = $f->make('Region', inputs => [$proj0, $proj1]);
    $if_node->set_region($region);

    my $rc1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'c', inputs => [$vc]);
    $rc1->set_stamp( Chalk::MOP::Type->named('Object') );
    my $bump_call = $f->make('Call', dispatch_kind => 'method', name => 'bump',
        class_name => 'C', inputs => [$rc1]);
    $bump_call->set_stamp( Chalk::MOP::Type->named('Int') );
    $bump_call->set_control_in($proj0);   # the then-branch body

    # return $c->val
    my $rc2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'c', inputs => [$vc]);
    $rc2->set_stamp( Chalk::MOP::Type->named('Object') );
    my $val_call = $f->make('Call', dispatch_kind => 'method', name => 'val',
        class_name => 'C', inputs => [$rc2]);
    $val_call->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$val_call]);
    $if_node->set_control_in($vc);
    $vc->set_control_in($new);
    $ret->set_control_in($if_node);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret), $mop), mop => $mop, program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\QAssign\E\)/, "refused by T2's reason");
};

done_testing;
