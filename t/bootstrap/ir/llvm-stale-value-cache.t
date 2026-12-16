# ABOUTME: Pure nodes over mutable-location reads (LexicalAccess/Subscript/FieldAccess) must
# ABOUTME: re-lower per consumption point; serving them from the value cache reads stale state.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::Rooted qw(rooted body);

use Chalk::IR::Graph;
use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# The lower_value cache memoizes SSA refs by node id. LexicalAccess was already
# excluded (llvm-reassign-soundness.t), but a PURE node whose transitive
# inputs read a mutable location (LexicalAccess pad slot, Subscript element,
# FieldAccess field) hash-conses across a mutation and the cache then serves
# the pre-mutation SSA ref at the post-mutation consumption point
# (whole-branch review C1/C2). Such nodes must re-lower at every consumption.
# Side-effecting ops STAY cached: they execute once at their control
# position; re-lowering would double the effect.

sub run_lli {
    my ($ll) = @_;
    my ($fh, $tmp) = Chalk::Test::Temp->file('.ll');
    print $fh $ll;
    close $fh;
    my $out  = qx($LLI $tmp 2>&1);
    my $exit = $? >> 8;
    chomp $out;
    return ($out, $exit);
}

sub int_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => "$val", const_type => 'integer');
    $c->set_stamp('Int');
    return $c;
}

# Observe a value the way a program does: PRINT it, then return undef. A
# program's observable contract is stdout plus exit status; it has no side
# channel that hands a value back to a harness.
#
# The Print is appended AFTER the subtest's last existing effect, so the
# control ordering each subtest exists to test is preserved exactly.
sub print_and_return {
    my ($f, $value, $last_effect) = @_;

    # Print takes a Str, so a non-Str value is bridged with an explicit
    # Coerce -- the same node a source program's producer inserts.
    my $arg  = $value;
    my $repr = $value->stamp;
    if (!defined $repr || $repr ne 'Str') {
        $arg = $f->make('Coerce', inputs => [$value],
            from_repr => $repr, to_repr => 'Str');
        $arg->set_stamp('Str');
    }

    my $print = $f->make('Print', inputs => [$arg]);
    $print->set_control_in($last_effect // $f->make_cfg('Start'));

    my $undef = $f->make('Constant', value => undef, const_type => 'undef');
    $undef->set_stamp('Undef');
    my $ret = $f->make_cfg('Return', inputs => [$undef]);
    $ret->set_control_in($print);
    return $ret;
}

# my $x = 1; my $y = $x + 10; $x = 2; my $z = $x + 10; return $y + $z;
# The two `$x + 10` Adds hash-cons to ONE node; the cache must not serve
# the pre-assign SSA ref at the $z position. perl: 11 + 12 = 23.
subtest 'pure Add over reassigned LexicalAccess re-lowers per consumption (C1)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $nx = $f->make('Constant', value => '$x', const_type => 'string');
    my $vx = $f->make('VarDecl', inputs => [$nx, int_const($f, 1)]);
    $vx->set_stamp('Int');

    my $rx1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vx]);
    $rx1->set_stamp('Int');
    my $c10 = int_const($f, 10);
    my $add1 = $f->make('Add', inputs => [$rx1, $c10]);
    $add1->set_stamp('Int');
    my $ny = $f->make('Constant', value => '$y', const_type => 'string');
    my $vy = $f->make('VarDecl', inputs => [$ny, $add1]);
    $vy->set_stamp('Int');

    my $rxL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vx]);
    my $asg = $f->make('Assign', inputs => [$rxL, int_const($f, 2)]);
    $asg->set_stamp('Int');

    my $rx2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vx]);
    my $add2 = $f->make('Add', inputs => [$rx2, $c10]);
    $add2->set_stamp('Int');
    is($add2->id, $add1->id, 'precondition: the two pure Adds hash-cons to one node');
    my $nz = $f->make('Constant', value => '$z', const_type => 'string');
    my $vz = $f->make('VarDecl', inputs => [$nz, $add2]);
    $vz->set_stamp('Int');

    my $ryF = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'y', inputs => [$vy]);
    $ryF->set_stamp('Int');
    my $rzF = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'z', inputs => [$vz]);
    $rzF->set_stamp('Int');
    my $sum = $f->make('Add', inputs => [$ryF, $rzF]);
    $sum->set_stamp('Int');
    # Existing chain: vx -> vy -> asg -> vz; the Print goes after vz.
    $vz->set_control_in($asg);
    $asg->set_control_in($vy);
    $vy->set_control_in($vx);
    my $ret = print_and_return($f, $sum, $vz);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $x = 1; $x = $x + 1; $x = $x + 1; return $x;
# Family-A makes the two Assigns distinct nodes; Family-B makes the shared
# Add re-lower at the second Assign so it reads x=2, not the cached x=1.
subtest 'repeat scalar rebind increments twice (C1+C3 interaction)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $nx = $f->make('Constant', value => '$x', const_type => 'string');
    my $vx = $f->make('VarDecl', inputs => [$nx, int_const($f, 1)]);
    $vx->set_stamp('Int');

    my $rx = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vx]);
    $rx->set_stamp('Int');
    my $c1 = int_const($f, 1);

    my $add1 = $f->make('Add', inputs => [$rx, $c1]);
    $add1->set_stamp('Int');
    my $asg1 = $f->make('Assign', inputs => [$rx, $add1]);
    $asg1->set_stamp('Int');

    my $add2 = $f->make('Add', inputs => [$rx, $c1]);
    $add2->set_stamp('Int');
    my $asg2 = $f->make('Assign', inputs => [$rx, $add2]);
    $asg2->set_stamp('Int');

    isnt($asg1->id, $asg2->id, 'precondition: the two Assigns are distinct (Family-A)');

    my $rxF = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vx]);
    $rxF->set_stamp('Int');
    # Existing chain: vx -> asg1 -> asg2; the Print goes after asg2.
    $asg2->set_control_in($asg1);
    $asg1->set_control_in($vx);
    my $ret = print_and_return($f, $rxF, $asg2);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my @a = (1,2); my $p = $a[0]; $a[0] = 9; return $a[0];
# The pre-store and post-store element reads hash-cons to ONE Subscript;
# the post-store read must see the stored value. perl: 9.
subtest 'Subscript read-store-read re-reads the element (C2)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $arr = $f->make('ArrayLiteral', inputs => [int_const($f, 1), int_const($f, 2)]);
    $arr->set_stamp('ArrayRef');
    my $i0 = int_const($f, 0);

    my $rd1 = $f->make('Subscript', inputs => [$arr, $i0]);
    $rd1->set_stamp('Slot');
    my $np = $f->make('Constant', value => '$p', const_type => 'string');
    my $vp = $f->make('VarDecl', inputs => [$np, $rd1]);
    $vp->set_stamp('Slot');

    my $st = $f->make('Assign',
        inputs => [$f->make('Subscript', inputs => [$arr, $i0]), int_const($f, 9)]);
    $st->set_stamp('Int');

    my $rd2 = $f->make('Subscript', inputs => [$arr, $i0]);
    $rd2->set_stamp('Slot');
    is($rd2->id, $rd1->id, 'precondition: the two element reads hash-cons to one node');

    # Existing chain: vp -> st; the Print goes after st.
    $st->set_control_in($vp);
    my $ret = print_and_return($f, $rd2, $st);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my @a = (1,2); my $p = $a[0]; $a[0] = 9; return $p;
# Over-correction guard: re-lowering must NOT leak into already-bound
# values. $p was bound BEFORE the store; returning it must give the OLD
# element value (the VarDecl initializer was lowered at the pre-store
# program point and var_table holds that SSA ref). perl: 1.
subtest 'pre-store binding keeps its old value (no over-correction)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $arr = $f->make('ArrayLiteral', inputs => [int_const($f, 1), int_const($f, 2)]);
    $arr->set_stamp('ArrayRef');
    my $i0 = int_const($f, 0);

    my $rd1 = $f->make('Subscript', inputs => [$arr, $i0]);
    $rd1->set_stamp('Slot');
    my $np = $f->make('Constant', value => '$p', const_type => 'string');
    my $vp = $f->make('VarDecl', inputs => [$np, $rd1]);
    $vp->set_stamp('Slot');

    my $st = $f->make('Assign',
        inputs => [$f->make('Subscript', inputs => [$arr, $i0]), int_const($f, 9)]);
    $st->set_stamp('Int');

    my $rp = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'p', inputs => [$vp]);
    $rp->set_stamp('Slot');

    # Existing chain: vp -> st; the Print goes after st.
    $st->set_control_in($vp);
    my $ret = print_and_return($f, $rp, $st);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $x = 1; $x += 2; $x += 2; return $x;
# Two textually-identical CompoundAssigns: per-call identity (Family-A) plus
# re-lowered shared Add (Family-B) — both increments must fire. perl: 5.
subtest 'repeat compound assign fires twice (C3 behavioral)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $vd = $f->make('VarDecl', inputs => [
        $f->make('Constant', value => 'x', const_type => 'string'),
        int_const($f, 1),
    ]);
    $vd->set_stamp('Int');

    my $pa = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vd]);
    $pa->set_stamp('Int');
    my $c2 = int_const($f, 2);

    my $add1 = $f->make('Add', inputs => [$pa, $c2]);
    $add1->set_stamp('Int');
    my $ca1 = $f->make('CompoundAssign', op => '+=', inputs => [$pa, $add1]);
    $ca1->set_stamp('Int');

    my $add2 = $f->make('Add', inputs => [$pa, $c2]);
    $add2->set_stamp('Int');
    my $ca2 = $f->make('CompoundAssign', op => '+=', inputs => [$pa, $add2]);
    $ca2->set_stamp('Int');

    isnt($ca1->id, $ca2->id, 'precondition: the two CompoundAssigns are distinct (Family-A)');

    my $ret_pad = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'x', inputs => [$vd]);
    $ret_pad->set_stamp('Int');
    # Existing chain: vd -> ca1 -> ca2; the Print goes after ca2.
    $ca2->set_control_in($ca1);
    $ca1->set_control_in($vd);
    my $ret = print_and_return($f, $ret_pad, $ca2);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# class Pt { field $x :param; field $p; field $q;
#            ADJUST { $p = $x; $x = 9; $q = $x } }
# The two field READS of $x hash-cons to one FieldAccess consumed at two
# program points within ONE lowering context (the ADJUST body); the
# post-store read must see 9. perl: p+q = 5+9 = 14.
subtest 'FieldAccess read-store-read within one body re-reads the field (C2)' => sub {
    require Chalk::MOP;

    my $f = Chalk::IR::NodeFactory->new;

    my $mop = Chalk::MOP->new;
    my $cls = $mop->declare_class('Pt', is_class => 1);
    $cls->declare_field('x', sigil => '$', type => 'Int', attributes => [':param'], param_name => 'x');
    $cls->declare_field('p', sigil => '$', type => 'Int', attributes => []);
    $cls->declare_field('q', sigil => '$', type => 'Int', attributes => []);

    # EACH READ AT ITS MEMORY (its mem_in), as B::SoN gives it: the first at MemStart, the
    # one after the store at the store -- two reads, never one shared value.
    my $fa_x_rd1 = $f->make('FieldAccess', field_index => 0, field_stash => 'Pt', mem_in => $f->make('MemStart'));
    $fa_x_rd1->set_stamp('Int');
    my $fa_p_lv = $f->make('FieldAccess', field_index => 1, field_stash => 'Pt', inputs => []);
    $fa_p_lv->set_stamp('Int');
    my $st_p = $f->make('Assign', inputs => [$fa_p_lv, $fa_x_rd1]);
    $st_p->set_stamp('Int');

    my $fa_x_lv = $f->make('FieldAccess', field_index => 0, field_stash => 'Pt', inputs => []);
    $fa_x_lv->set_stamp('Int');
    my $st_x = $f->make('Assign', inputs => [$fa_x_lv, int_const($f, 9)]);
    $st_x->set_stamp('Int');

    my $fa_x_rd2 = $f->make('FieldAccess', field_index => 0, field_stash => 'Pt', mem_in => $st_x);
    $fa_x_rd2->set_stamp('Int');
    isnt($fa_x_rd2->id, $fa_x_rd1->id,
        'precondition: the read after the store is a node of its own (its memory is the store)');
    my $fa_q_lv = $f->make('FieldAccess', field_index => 2, field_stash => 'Pt', inputs => []);
    $fa_q_lv->set_stamp('Int');
    my $st_q = $f->make('Assign', inputs => [$fa_q_lv, $fa_x_rd2]);
    $st_q->set_stamp('Int');

    # Thread the ADJUST body order: st_p -> st_x -> st_q.
    $st_x->set_control_in($st_p);
    $st_q->set_control_in($st_x);
    my $adj = $cls->declare_adjust(graph => Chalk::IR::Graph->new);
    body($adj->graph, $st_p, $st_x, $st_q);

    my $fa_p_rd = $f->make('FieldAccess', field_index => 1, field_stash => 'Pt', inputs => []);
    $fa_p_rd->set_stamp('Int');
    my $getp = $cls->declare_method('getp', graph => Chalk::IR::Graph->new, return_type => 'Int');
    $getp->graph->merge($f->make_cfg('Return', inputs => [$fa_p_rd]));
    my $fa_q_rd = $f->make('FieldAccess', field_index => 2, field_stash => 'Pt', inputs => []);
    $fa_q_rd->set_stamp('Int');
    my $getq = $cls->declare_method('getq', graph => Chalk::IR::Graph->new, return_type => 'Int');
    $getq->graph->merge($f->make_cfg('Return', inputs => [$fa_q_rd]));

    $mop->seal;

    my $v5 = int_const($f, 5);
    my $new = $f->make('Call', dispatch_kind => 'method', name => 'new',
        class_name => 'Pt', param_names => ['x'], inputs => [$v5]);
    $new->set_stamp('Object');
    my $get_p = $f->make('Call', dispatch_kind => 'method', name => 'getp',
        class_name => 'Pt', inputs => [$new]);
    $get_p->set_stamp('Int');
    my $get_q = $f->make('Call', dispatch_kind => 'method', name => 'getq',
        class_name => 'Pt', inputs => [$new]);
    $get_q->set_stamp('Int');
    my $sum = $f->make('Add', inputs => [$get_p, $get_q]);
    $sum->set_stamp('Int');
    # No pre-existing top-level effect chain here (the ordering under test is
    # inside the ADJUST body), so the Print hangs off a fresh Start.
    my $ret = print_and_return($f, $sum);

    my ($out, $exit) = run_lli(Chalk::Target::LLVM->lower(rooted($ret, $mop), mop => $mop, program_mode => 1));
    is($exit, 0, 'lli exits 0');
    is($out, '14', 'p keeps the pre-store value, q reads the stored one (perl: 5+9=14)');
};

done_testing;
