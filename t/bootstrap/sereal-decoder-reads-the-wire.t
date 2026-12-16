# ABOUTME: Chalk::Sereal::Decoder reads the subset of Sereal B::SoN writes (v5, uncompressed,
# ABOUTME: no shared keys or deduped strings) and refuses anything else by name.

use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Sereal::Decoder ();
use JSON::PP ();

# A v5 document, uncompressed, no header suffix, around a body.
sub doc ($body) { return "=\xF3rl\x05\x00" . $body }
sub decode ($bytes) { return Chalk::Sereal::Decoder->new->decode($bytes) }
sub refused ($bytes) { return eval { decode($bytes); 1 } ? 'decoded' : $@ =~ s/\n\z//r }

subtest 'each tag of the subset' => sub {
    is decode( doc("\x00") ), 0, 'POS_0';
    is decode( doc("\x0f") ), 15, 'POS_15';
    is decode( doc("\x10") ), -16, 'NEG_16';
    is decode( doc("\x1f") ), -1, 'NEG_1';
    is decode( doc("\x20\xac\x02") ), 300, 'VARINT (two bytes)';
    is decode( doc("\x21\xd7\x04") ), -300, 'ZIGZAG';
    is decode( doc( "\x23" . pack( 'd<', 1.5 ) ) ), 1.5, 'DOUBLE';
    is decode( doc( "\x22" . pack( 'f<', 0.5 ) ) ), 0.5, 'FLOAT';
    is decode( doc("\x25") ), undef, 'UNDEF';
    is decode( doc("\x39") ), undef, 'CANONICAL_UNDEF';
    ok decode( doc("\x3b") ) && builtin::is_bool( decode( doc("\x3b") ) ), 'TRUE is a boolean';
    ok !decode( doc("\x3a") ) && builtin::is_bool( decode( doc("\x3a") ) ), 'FALSE is a boolean';
    ok decode( doc("\x35") ), 'YES';
    ok !decode( doc("\x34") ), 'NO';
    is decode( doc("\x63abc") ), 'abc', 'SHORT_BINARY';
    is decode( doc("\x26\x03abc") ), 'abc', 'BINARY';
    is decode( doc("\x27\x05caf\xc3\xa9") ), "caf\x{e9}", 'STR_UTF8 is characters';
    is decode( doc("\x27\x03\xe2\x98\xba") ), "\x{263a}", 'STR_UTF8 above U+00FF';
    is_deeply decode( doc("\x42\x01\x02") ), [ 1, 2 ], 'ARRAYREF_2';
    is_deeply decode( doc("\x51\x61k\x07") ), { k => 7 }, 'HASHREF_1';
    is_deeply decode( doc("\x28\x2b\x02\x01\x02") ), [ 1, 2 ], 'REFN ARRAY';
    is_deeply decode( doc("\x28\x2a\x01\x61k\x07") ), { k => 7 }, 'REFN HASH';
    is decode( doc("\x3f\x3f\x05") ), 5, 'PAD is skipped';
    is decode( doc("\x85") ), 5, 'the track bit is ignored';
};

subtest 'anything else is refused by name' => sub {
    like refused("=srl\x05\x00\x00"), qr/not a Sereal document/, 'a wrong magic';
    like refused("=\xF3rl\x07\x00\x00"), qr/protocol version 7/, 'another version';
    like refused("=\xF3rl\x25\x00\x00"), qr/compressed/, 'a compressed document';
    like refused( doc("\x2f\x01") ), qr/COPY/, 'COPY';
    like refused( doc("\x29\x01") ), qr/REFP/, 'REFP';
    like refused( doc("\x2c\x63Foo\x00") ), qr/OBJECT/, 'an object';
    like refused( doc("\x2b\x00") ), qr/ARRAY outside a reference/, 'a bare ARRAY';
    like refused( doc("\x20\x80") ), qr/truncated/, 'a truncated varint';
    like refused( doc("\x26\x09abc") ), qr/truncated/, 'a string past the end';
    like refused( doc("\x01\x02") ), qr/after the body/, 'bytes after the body';
};

# THE TRANSCODE (step 1 of the move to Sereal): B::SoN's sereal wire is its
# JSON wire, so decoding it must give what JSON::PP gives for the JSON.
my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
SKIP: {
    skip 'perl5-son or perl 5.44 not found', 1 unless -f "$SON/B/SoN.pm" && -x $PERL;
    sub plain ($d) {
        return [ map { plain($_) } $d->@* ] if ref $d eq 'ARRAY';
        return { map { ( $_ => plain( $d->{$_} ) ) } keys $d->%* } if ref $d eq 'HASH';
        return $d ? 1 : 0 if ref $d eq 'JSON::PP::Boolean' || builtin::is_bool($d);
        return $d;
    }
    subtest 'B::SoN\'s sereal wire is its JSON wire' => sub {
        for my $src ( 'my @n = (0, 15, -16, 300, -300, 1.5, 2**40); print "@n\n";',
            'my $s = "caf\x{e9} \x{263a}"; print length($s), "\n";',
            'use experimental "class"; class P { field $x :param :reader = 1; method d { $x * 2 } } print P->new(x => 2)->d, "\n";' ) {
            my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
            binmode $fh, ':utf8';
            print $fh "use 5.42.0;\nuse utf8;\n$src\n";
            close $fh;
            my $sereal = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
            my $json   = qx($PERL -I$SON -MO=SoN,json,package=main $tmp 2>/dev/null);
            is_deeply plain( decode($sereal) ), plain( JSON::PP->new->utf8->decode($json) ), substr( $src, 0, 40 );
        }
    };
}

done_testing;
