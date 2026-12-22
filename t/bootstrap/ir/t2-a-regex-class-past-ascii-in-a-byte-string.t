# ABOUTME: \w \s \d and \b against a byte past ASCII, in a program whose strings are all bytes: under
# ABOUTME: unicode_strings (/u) the byte is its Latin-1 character, by Unicode's rules; without (/d), never one.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/graph-no-body-stmts.t: a file's UTF-8
# bytes, read with no layer, against qr/\bfield\s+\$body_stmts\b/ -- stopped:
# "a regex's \d \w \s ... against a character past ASCII").
# (T2's strings are all bytes in a program with no string constant past
# ASCII and no utf8::decode: each character is a byte, 0..255.)

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $body = <<'EOB';
my @b = map { chr } 0x80 .. 0xFF;
print join( '', map { /\w/ ? 'w' : /\s/ ? 's' : /\d/ ? 'd' : '.' } @b ), "\n";
print join( '', map { /\W/ ? 'W' : '-' } @b[ 0x2A .. 0x3A ] ), "\n";
my %c = map { ( $_ => chr ) } 0xC2, 0xA7, 0xA0, 0xE9, 0xB2;   # (made at run time: perl folds a constant)
my $s = 'a' . $c{0xC2} . $c{0xA7} . 'b' . $c{0xA0} . 'c';
my @w = $s =~ /(\w+)/g;
print scalar(@w), ' ', join( ',', map { length } @w ), "\n";
print scalar( () = $s =~ /\s/g ), "\n";
print( ( $c{0xE9} . 'x' ) =~ /\bx/ ? "b\n" : "nb\n" );
print( ( 'x' . $c{0xE9} ) =~ /x\b/ ? "b\n" : "nb\n" );
print( ( '1' . $c{0xB2} ) =~ /\A\d+\z/ ? "d\n" : "nd\n" );
print( $s =~ /\bc\z/ ? "bc\n" : "nbc\n" );
EOB

for my $case ( [ "use v5.42;\n", 'under unicode_strings (/u)' ], [ "use v5.42; no feature 'unicode_strings';\n", 'without unicode_strings (/d)' ] ) {
    my $r = tap( $case->[0] . $body );
    is $r->{verdict}, 'SAME', $case->[1] or diag $r->{why} // explain $r;
}

# NEVER WRONG: a program that may have a UTF-8 tagged string (utf8::decode)
my $r = tap( "use v5.42;\nmy \$s = 'a' . chr(0xC3) . chr(0xA9); utf8::decode(\$s); print \$s =~ /\\A\\w+\\z/ ? \"w\\n\" : \"nw\\n\";\n" );
ok $r->{verdict} ne 'DIFFERS' || ( $r->{llvm}{out} // '' ) eq '' && ( $r->{llvm}{err} // '' ) =~ /\AT2: /,
    'a decoded string past ASCII: refused or stopped, never a wrong answer' or diag explain $r;

done_testing;
