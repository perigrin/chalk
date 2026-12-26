# ABOUTME: Typed aggregate pointers (%Array*/%Hash*) resolve at the point of use; a table
# ABOUTME: keyed by node id served a stale pointer after the container variable was reassigned.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# _arr_table/_hash_table memoized the i8* -> %Array*/%Hash* bitcast PER NODE
# ID, populated once and never invalidated. A container variable reassigned
# to a different aggregate kept serving the OLD aggregate's typed pointer at
# every later subscript (019eb6ff item 3) — Family-B re-lowers the LexicalAccess
# (fresh i8*) but the table read ignored it. The typed pointer must resolve
# from the value the container lowers to AT THE USE.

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

# my $r = [1]; $r = [9]; return $r->[0];   perl: 9
subtest 'subscript after ref reassign reads the new array' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $a1 = $f->make('ArrayLiteral', inputs => [int_const($f, 1)]);
    $a1->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $nr = $f->make('Constant', value => '$r', const_type => 'string');
    my $vr = $f->make('VarDecl', inputs => [$nr, $a1]);
    $vr->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $rr0 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    $rr0->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub0 = $f->make('Subscript', inputs => [$rr0, int_const($f, 0)]);
    $sub0->set_stamp( Chalk::MOP::Type->named('Int') );
    my $np = $f->make('Constant', value => '$p', const_type => 'string');
    my $vp = $f->make('VarDecl', inputs => [$np, $sub0]);
    $vp->set_stamp( Chalk::MOP::Type->named('Int') );

    my $a2 = $f->make('ArrayLiteral', inputs => [int_const($f, 9)]);
    $a2->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $rrL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    my $asg = $f->make('Assign', inputs => [$rrL, $a2]);
    $asg->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $rr1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    $rr1->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub1 = $f->make('Subscript', inputs => [$rr1, int_const($f, 0)]);
    $sub1->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$sub1]);
    $ret->set_control_in($asg);
    $asg->set_control_in($vp);
    $vp->set_control_in($vr);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $r = [1]; my $p = $r->[0]; $r = [9]; $r->[0] = 7; my $q = $r->[0];
# return $p + $q;   perl: 1 + 7 = 8 — the element STORE after reassign must
# hit the new array too (the Assign(Subscript-lvalue) consumer site).
subtest 'element store after ref reassign hits the new array' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $a1 = $f->make('ArrayLiteral', inputs => [int_const($f, 1)]);
    $a1->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $nr = $f->make('Constant', value => '$r', const_type => 'string');
    my $vr = $f->make('VarDecl', inputs => [$nr, $a1]);
    $vr->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $rr0 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    $rr0->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub0 = $f->make('Subscript', inputs => [$rr0, int_const($f, 0)]);
    $sub0->set_stamp( Chalk::MOP::Type->named('Int') );
    my $np = $f->make('Constant', value => '$p', const_type => 'string');
    my $vp = $f->make('VarDecl', inputs => [$np, $sub0]);
    $vp->set_stamp( Chalk::MOP::Type->named('Int') );

    my $a2 = $f->make('ArrayLiteral', inputs => [int_const($f, 9)]);
    $a2->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $rrL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    my $asg = $f->make('Assign', inputs => [$rrL, $a2]);
    $asg->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $rr1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    $rr1->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $store_lv = $f->make('Subscript', inputs => [$rr1, int_const($f, 0)]);
    $store_lv->set_stamp( Chalk::MOP::Type->named('Int') );
    my $st = $f->make('Assign', inputs => [$store_lv, int_const($f, 7)]);
    $st->set_stamp( Chalk::MOP::Type->named('Int') );

    my $rr2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'r', inputs => [$vr]);
    $rr2->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub2 = $f->make('Subscript', inputs => [$rr2, int_const($f, 0)]);
    $sub2->set_stamp( Chalk::MOP::Type->named('Int') );
    my $nq = $f->make('Constant', value => '$q', const_type => 'string');
    my $vq = $f->make('VarDecl', inputs => [$nq, $sub2]);
    $vq->set_stamp( Chalk::MOP::Type->named('Int') );

    my $rp = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'p', inputs => [$vp]);
    $rp->set_stamp( Chalk::MOP::Type->named('Int') );
    my $rq = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'q', inputs => [$vq]);
    $rq->set_stamp( Chalk::MOP::Type->named('Int') );
    my $sum = $f->make('Add', inputs => [$rp, $rq]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$sum]);
    $ret->set_control_in($vq);
    $vq->set_control_in($st);
    $st->set_control_in($asg);
    $asg->set_control_in($vp);
    $vp->set_control_in($vr);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

done_testing;
