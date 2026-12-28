# ABOUTME: A string's utf8 tag is set by a coercion only (owner, 2026-12-22): in the runtime, the
# ABOUTME: tag's constructor and the coercion functions; no node, printer or Impl function sets it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

my sub slurp ($f) { open my $fh, '<:raw', $f or die "$f: $!"; local $/; return scalar readline $fh }

# The coercions: each makes a string's characters of its bytes, checked (or, a
# constant's, encoded by T2 itself; or a byte string's that meets a character
# string, and what the two make; or a piece or copies of one tagged; or chr,
# which encodes the character it is given, as the utf8 spec has it).
my %COERCION = map { ( $_ => 1 ) } qw(t2_str_utf8 t2_utf8_decode t2_const_utf8 t2_upgrade t2_concat_u t2_like t2_chr);
my $SETS = qr/\@t2_str_utf8\(|insertvalue %Str [^\n]*, i8 1, 2\b/;

my $rt = slurp('lib/Chalk/Target/LLVM/Runtime.pm');
my %sets;
while ( $rt =~ /^define [^\n]*?\@(t2_\w+)\(.*?^\}$/msg ) {
    my ( $name, $body ) = ( $1, $& );
    $body =~ s/\A[^\n]*\n//;   # (its own definition line)
    $sets{$name} = 1 if $body =~ $SETS || $name eq 't2_str_utf8';
}
ok( $sets{t2_utf8_decode}, 'utf8::decode is a coercion that sets the tag' );
is_deeply( [ sort grep { !$COERCION{$_} } keys %sets ], [], 'no other runtime function sets the utf8 tag' );

for my $f ( glob('lib/Chalk/Target/LLVM/Node/*.pm'), 'lib/Chalk/Target/LLVM/Printer.pm', 'lib/Chalk/Target/LLVM/Runtime/Impl.ll' ) {
    unlike( slurp($f), $SETS, "$f sets no utf8 tag" );
}

done_testing;
