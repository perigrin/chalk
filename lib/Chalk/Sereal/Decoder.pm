# ABOUTME: Reads a Sereal document into perl data: the subset B::SoN writes (protocol v5,
# ABOUTME: uncompressed, no shared keys, no deduped strings), refusing anything else by name.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::MOP::Type;

# THE SUBSET (perl5-son SoN::Serialize::Sereal::to_sereal; the format is
# Sereal's sereal_spec.pod): integers (POS, NEG, VARINT, ZIGZAG), FLOAT and
# DOUBLE, UNDEF, the booleans, strings (SHORT_BINARY, BINARY, STR_UTF8),
# arrays and hashes behind a reference, PAD, and types: a frozen object of
# SoN::MOP::Type or Chalk::MOP::Type (or its ::Object or ::Union), its name for its body,
# and a reference back to one already read. Anything else -- another object, a
# back reference to anything else, a copy, an alias, a weak reference, a
# regexp, a compressed body -- is no part of the wire, and is refused by name
# rather than guessed at. Every length is checked against what is left.
class Chalk::Sereal::Decoder {
    field $doc = '';
    field $at  = 0;
    # Sereal's offsets count from the body's first byte, which is 1.
    field $body = 0;
    field %class_at;   # where a class was named => its name
    field %type_at;    # where a type's frozen body starts => the type

    my @TAG_NAME = (
        ( ('POS') x 16 ), ( ('NEG') x 16 ),
        qw(VARINT ZIGZAG FLOAT DOUBLE LONG_DOUBLE UNDEF BINARY STR_UTF8 REFN REFP HASH ARRAY OBJECT OBJECTV ALIAS COPY
           WEAKEN REGEXP OBJECT_FREEZE OBJECTV_FREEZE NO YES RESERVED_0 RESERVED_1 FLOAT_128 CANONICAL_UNDEF FALSE TRUE
           NEG_VARINT PACKET_START EXTEND PAD),
        ( ('ARRAYREF') x 16 ), ( ('HASHREF') x 16 ), ( ('SHORT_BINARY') x 32 ) );

    # decode($bytes) -> the document's one value.
    method decode ($bytes) {
        $doc = $bytes;
        $at  = 0;
        $self->refuse('not a Sereal document of protocol 3 or later') unless $self->bytes(4) eq "=\xF3rl";
        my $vt = ord $self->bytes(1);
        $self->refuse('a compressed document (type ' . ( $vt >> 4 ) . ')') if $vt >> 4;
        $self->refuse( 'protocol version ' . ( $vt & 15 ) . ' (the wire is version 5)' ) unless ( $vt & 15 ) == 5;
        my $suffix = $self->varint;
        if ($suffix) {
            my $bits = ord $self->bytes(1);
            $self->refuse('user meta data in the header') if $bits & 1;
            $self->bytes( $suffix - 1 );
        }
        $body = $at - 1;
        %class_at = %type_at = ();
        my $value = $self->item;
        $self->refuse( ( length($doc) - $at ) . ' bytes after the body' ) if $at < length $doc;
        return $value;
    }

    # item -> the next tagged value.
    method item () {
        my $tag = ord( $self->bytes(1) ) & 0x7f;   # (the track bit: nothing refers back to it here)
        return $tag if $tag < 16;
        return $tag - 32 if $tag < 32;
        return $self->varint if $tag == 0x20;
        if ( $tag == 0x21 ) { my $z = $self->varint; return $z & 1 ? -( $z >> 1 ) - 1 : $z >> 1 }   # (perl's ^ is unsigned)
        return unpack( 'f<', $self->bytes(4) ) if $tag == 0x22;
        return unpack( 'd<', $self->bytes(8) ) if $tag == 0x23;
        return undef if $tag == 0x25 || $tag == 0x39;
        return $self->bytes( $self->varint ) if $tag == 0x26;
        if ( $tag == 0x27 ) {
            my $s = $self->bytes( $self->varint );
            utf8::decode($s) or $self->refuse('a STR_UTF8 that is not UTF-8');
            return $s;
        }
        if ( $tag == 0x28 ) {
            my $next = ord( $self->bytes(1) ) & 0x7f;
            return $self->array( $self->varint ) if $next == 0x2b;
            return $self->hash( $self->varint ) if $next == 0x2a;
            $self->refuse( 'a reference to a ' . $TAG_NAME[$next] . ' (the wire refers only to arrays and hashes)' );
        }
        return true if $tag == 0x3b || $tag == 0x35;
        return false if $tag == 0x3a || $tag == 0x34;
        return $self->item if $tag == 0x3f;
        return $self->array( $tag & 15 ) if ( $tag & 0x70 ) == 0x40;
        return $self->hash( $tag & 15 ) if ( $tag & 0x70 ) == 0x50;
        return $self->bytes( $tag & 31 ) if $tag >= 0x60;
        return $self->type( $self->class_name ) if $tag == 0x32;
        return $self->type( $class_at{ $self->varint } // $self->refuse('an object whose class is named nowhere before it') ) if $tag == 0x33;
        return $type_at{ $self->varint } // $self->refuse('a reference back (REFP) to what is no type') if $tag == 0x29;
        $self->refuse("$TAG_NAME[$tag] outside a reference") if $tag == 0x2a || $tag == 0x2b;
        $self->refuse("the tag $TAG_NAME[$tag] ($tag), which is no part of the wire");
    }

    # class_name -> the class an OBJECT_FREEZE names, kept for those after it.
    method class_name () {
        my $where = $at - $body;
        my $class = $self->item;
        $self->refuse('an object whose class is no string') if !defined $class || ref $class;
        $class_at{$where} = $class;
        return $class;
    }

    # type($class) -> the type whose frozen body, an array of its name, is next.
    method type ($class) {
        $self->refuse("an object of class $class, which is no type") unless $class =~ /\A(?:SoN|Chalk)::MOP::Type(?:::(?:Object|Union))?\z/;
        my $ref   = ord( $self->bytes(1) ) & 0x7f;
        my $where = $at - $body;
        my $array = ord( $self->bytes(1) ) & 0x7f;
        $self->refuse('a type frozen to anything but its name') unless $ref == 0x28 && $array == 0x2b && $self->varint == 1;
        my $type = Chalk::MOP::Type->THAW( 'Sereal', $self->item );
        $type_at{$where} = $type;
        return $type;
    }

    # array($n) -> a reference to the next $n values.
    method array ($n) {
        return [ map { $self->item } 1 .. $n ];
    }

    # hash($n) -> a reference to the next $n key/value pairs.
    method hash ($n) {
        my %h;
        for ( 1 .. $n ) {
            my $key = $self->item;
            $self->refuse('a hash key that is no string') if !defined $key || ref $key;
            $h{$key} = $self->item;
        }
        return \%h;
    }

    # varint -> the next unsigned varint.
    method varint () {
        my ( $n, $shift ) = ( 0, 0 );
        while (1) {
            my $b = ord $self->bytes(1);
            $n |= ( $b & 0x7f ) << $shift;
            return $n unless $b & 0x80;
            $shift += 7;
            $self->refuse('a varint longer than 64 bits') if $shift > 63;
        }
    }

    # bytes($n) -> the next $n bytes.
    method bytes ($n) {
        $self->refuse("truncated: $n bytes wanted at $at, " . ( length($doc) - $at ) . ' left') if $at + $n > length $doc;
        my $b = substr $doc, $at, $n;
        $at += $n;
        return $b;
    }

    # refuse($why): stop, by name.
    method refuse ($why) { die "Chalk::Sereal::Decoder: $why\n" }
}

1;
