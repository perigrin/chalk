# ABOUTME: The LLVM nodes one family writes for one T1 node, as it writes them: nodes it makes, other
# ABOUTME: pieces among them, and the strings they print. It ends as a Piece, which does not change.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Node  ();
use Chalk::Target::LLVM::Piece ();

# This one does change, so it never leaves the method that made it.
class Chalk::Target::LLVM::Sequence {
    field @nodes;
    field @strings;

    # add(%node) -> a new LLVM node, next.
    method add (%node) {
        my $made = Chalk::Target::LLVM::Node::_n(%node);
        push @nodes, $made;
        return $made;
    }

    # string($node, $attribute, $text, $box) -> $node: that attribute is to be the number of the
    # string constant $text ($box: of its box as a scalar, too).
    method string ( $node, $attribute, $text, $box = false ) {
        push @strings, [ $node, $attribute, $text, $box ];
        return $node;
    }

    # take($piece) -> its value; its nodes and strings are next.
    method take ($piece) {
        push @nodes,   $piece->nodes->@*;
        push @strings, $piece->strings->@*;
        return $piece->result;
    }

    # piece($result) -> what is written so far, $result its value.
    method piece ( $result = undef ) {
        return Chalk::Target::LLVM::Piece->new( nodes => [@nodes], strings => [@strings], result => $result );
    }
}

1;
