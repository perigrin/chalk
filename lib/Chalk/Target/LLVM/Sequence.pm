# ABOUTME: The LLVM nodes one family writes for one T1 node, as it writes them: nodes it makes, other
# ABOUTME: pieces among them, and what they name in the module. It ends as a Piece, which does not change.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Node  ();
use Chalk::Target::LLVM::Piece ();

# This one does change, so it never leaves the method that made it.
class Chalk::Target::LLVM::Sequence {
    field @nodes;
    field @strings;
    field @globals;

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

    # global($name) -> the LLVM symbol of the package variable "main::x": letters and digits as they
    # are, `_` as `__`, every other byte as `_XX`, so that no two names have one symbol.
    method global ($name) {
        my $symbol = $name;
        utf8::encode($symbol);
        $symbol =~ s/([^A-Za-z0-9])/ $1 eq '_' ? '__' : sprintf( '_%02X', ord $1 ) /ge;
        push @globals, [ $name, "\@g_$symbol" ];
        return "\@g_$symbol";
    }

    # take($piece) -> its value; its nodes and strings are next.
    method take ($piece) {
        push @nodes,   $piece->nodes->@*;
        push @strings, $piece->strings->@*;
        push @globals, $piece->globals->@*;
        return $piece->result;
    }

    # piece($result) -> what is written so far, $result its value.
    method piece ( $result = undef ) {
        return Chalk::Target::LLVM::Piece->new( nodes => [@nodes], strings => [@strings], globals => [@globals], result => $result );
    }
}

1;
