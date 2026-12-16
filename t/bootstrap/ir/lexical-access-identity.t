# ABOUTME: Tests the Chalk LexicalAccess cross-graph identity contract (Phase 4b-2).
# ABOUTME: A pad slot's identity is its variable name, not the CV-local pad index (targ).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::Node::LexicalAccess;

# Phase 4b-2: `targ` is the Perl pad-slot index, which is CV-local and unstable
# across compilation units. It must NOT be identity-bearing, so that B::SoN IR
# loaded into Chalk hash-conses two semantically identical reads together. No
# Chalk consumer (LLVM backend, scheduler, elaborator) reads targ behaviorally;
# they resolve LexicalAccess -> VarDecl via inputs[0]. See LexicalAccess::content_hash.

my $a = Chalk::IR::Node::LexicalAccess->new(id => 'pad_a', targ => 1, sigil => '$', symbol => 'x');
my $b = Chalk::IR::Node::LexicalAccess->new(id => 'pad_b', targ => 2, sigil => '$', symbol => 'x');

isnt($a->targ, $b->targ, 'the two reads have different pad indices (the instability)');
is($a->content_hash, $b->content_hash,
    'identical varname + inputs produce identical content_hash despite different targ');

# targ is preserved as a (non-identity) field for diagnostics / round-trip.
is($a->targ, 1, 'targ still readable');
is($a->name, '$x', 'name is the qualified spelling');

# Regression guard: distinct variable names stay distinct.
my $y = Chalk::IR::Node::LexicalAccess->new(id => 'pad_y', targ => 1, sigil => '$', symbol => 'y');
isnt($a->content_hash, $y->content_hash,
    'different variable names produce different identity');

done_testing();
