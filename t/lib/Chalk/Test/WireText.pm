# ABOUTME: A test that matches the text of a wire chalk wrote: ->of(\%graphs) is to_wire's wire as
# ABOUTME: canonical, pretty JSON, ->read($text) the wire back. Lib writes and reads no text.
use v5.42.0;
use utf8;
use experimental 'class';

use JSON::PP ();
use Chalk::IR::Serialize::JSON ();

class Chalk::Test::WireText {
    # of(\%named_graphs) -> to_wire's wire as JSON text (perl characters).
    sub of ( $class, $graphs ) {
        return JSON::PP->new->canonical->pretty->encode( Chalk::IR::Serialize::JSON->to_wire($graphs) );
    }

    # read($text) -> the wire that JSON text (perl characters) spells, for the loader.
    sub read ( $class, $text ) {
        return JSON::PP->new->decode($text);
    }
}

1;
