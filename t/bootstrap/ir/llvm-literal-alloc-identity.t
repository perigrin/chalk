# ABOUTME: ArrayRef/HashRef literals are allocations: per-call identity so two
# ABOUTME: textually-identical literals are distinct mallocs, never one shared aggregate.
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


# An aggregate literal ALLOCATES (the Call(new) precedent: construction is
# an effect). Content hash-consing collapsed `[1,2]` and `[1,2]` to one
# node -> one malloc: a store through one "distinct" ref was visible
# through the other (019eb6ff item 4).

# Print the returned value on stdout, bracketed, instead of relying on a
# type-tag epilogue: rebuild the Return so the value flows through
# Coerce->Str into Prints hung off the graph's existing control chain.
# Three Prints (not a Concat) because Concat needs tracked lengths on both
# operands, which a Coerce'd Int does not have.
sub print_returned_value {
    my ($f, $ret_node) = @_;

    my $v = $ret_node->inputs->[0];
    my $s = $v;
    if ($v->stamp_name ne 'Str') {
        $s = $f->make('Coerce', inputs => [$v],
            from_repr => $v->stamp_name, to_repr => 'Str');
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

sub int_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => "$val", const_type => 'integer');
    $c->set_stamp( Chalk::MOP::Type->named('Int') );
    return $c;
}

sub str_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => $val, const_type => 'string');
    $c->set_stamp( Chalk::MOP::Type->named('Str') );
    return $c;
}

subtest 'aggregate constructors have per-call identity at the factory' => sub {
    my $f = Chalk::IR::NodeFactory->new;
    my $one = int_const($f, 1);

    my $a1 = $f->make('ArrayLiteral', inputs => [$one]);
    my $a2 = $f->make('ArrayLiteral', inputs => [$one]);
    isnt($a1->id, $a2->id, 'identical ArrayRef literals are distinct nodes');

    my $k = str_const($f, 'k');
    my $h1 = $f->make('HashLiteral', inputs => [$k, $one]);
    my $h2 = $f->make('HashLiteral', inputs => [$k, $one]);
    isnt($h1->id, $h2->id, 'identical HashRef literals are distinct nodes');
};

# my $a = [1, 2]; my $b = [1, 2]; $b->[0] = 9; return $a->[0];
# perl: 1 — the two literals are distinct arrays; the store through $b
# must not be visible through $a.
subtest 'identical array literals do not alias' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my ($one_a, $two_a) = (int_const($f, 1), int_const($f, 2));
    my $lit_a = $f->make('ArrayLiteral', inputs => [$one_a, $two_a]);
    $lit_a->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $na = $f->make('Constant', value => '$a', const_type => 'string');
    my $va = $f->make('VarDecl', inputs => [$na, $lit_a]);
    $va->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $lit_b = $f->make('ArrayLiteral', inputs => [$one_a, $two_a]);
    $lit_b->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    isnt($lit_b->id, $lit_a->id, 'precondition: the two literals are distinct nodes');
    my $nb = $f->make('Constant', value => '$b', const_type => 'string');
    my $vb = $f->make('VarDecl', inputs => [$nb, $lit_b]);
    $vb->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $rb = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'b', inputs => [$vb]);
    $rb->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $store_lv = $f->make('Subscript', inputs => [$rb, int_const($f, 0)]);
    $store_lv->set_stamp( Chalk::MOP::Type->named('Int') );
    my $st = $f->make('Assign', inputs => [$store_lv, int_const($f, 9)]);
    $st->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ra = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'a', inputs => [$va]);
    $ra->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $rd = $f->make('Subscript', inputs => [$ra, int_const($f, 0)]);
    $rd->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$rd]);
    $ret->set_control_in($st);
    $st->set_control_in($vb);
    $vb->set_control_in($va);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

done_testing;
