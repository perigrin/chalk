# ABOUTME: CHALK_T2_CHECK_HEAP=1 at lowering: a program that makes a value pointing at anything but a
# ABOUTME: block of the value's kind stops by name; off, the check is not in the program at all.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# run_checked($body, %global) -> (out and err, exit) of a main of $body beside the checking runtime
sub run_checked ( $globals, $body ) {
    my $main = "$globals\ndefine i32 \@main() {\n$body\n  ret i32 0\n}\n";
    my ( $fh, $ll ) = Chalk::Test::Temp->file('.ll');
    print $fh Chalk::Target::LLVM::Runtime->new( check => 1 )->reached($main), "\n$main";
    close $fh;
    my $out = qx($LLI $ll 2>&1);
    return ( $out, $? >> 8 );
}

my $BYTES = '@b = private constant [11 x i8] c"01234567hi\00"';
my $AT    = 'i8* getelementptr ([11 x i8], [11 x i8]* @b, i64 0, i64 8)';
my $PRINT = "  call void \@t2_print(%Str %s)";

{
    my ( $said, $exit ) = run_checked( $BYTES, "  %s = call %Str \@t2_str($AT, i64 2)\n$PRINT" );
    is( $exit, 255, 'a string of bytes with no header stops' );
    is( $said, "T2: heap check: a value of tag 0 points at no block of its kind\n", '...by name' );
}
{
    my ( $said, $exit ) = run_checked( $BYTES, "  %v = ptrtoint $AT to i64\n  %s = call %Slot \@t2_slot(i8 6, i64 %v)" );
    is( $exit, 255, 'an array reference to such bytes stops' );
    like( $said, qr/a value of tag 6 /, '...by its tag' );
}
{
    my ( $said, $exit ) = run_checked( '', "  %p = call i8* \@t2_alloc(i8 1, i64 3)\n  %v = ptrtoint i8* %p to i64\n  %s = call %Slot \@t2_slot(i8 9, i64 %v)" );
    is( $exit, 255, 'a block of another kind stops' );
}
{
    my ( $said, $exit ) = run_checked( '',
        "  %p = call i8* \@t2_alloc(i8 1, i64 3)\n  store i8 104, i8* %p\n  %q = getelementptr i8, i8* %p, i64 1\n  store i8 105, i8* %q\n  %s = call %Str \@t2_str(i8* %p, i64 2)\n$PRINT" );
    is( "$said$exit", 'hi0', 'a string of a block does not' );
    ( $said, $exit ) = run_checked( '', "  %s = call %Str \@t2_str(i8* null, i64 0)\n$PRINT" );
    is( "$said$exit", '0', 'nor does the empty string of no bytes' );
}

# WHOLE PROGRAMS, checked: what each tag points at; a variable on the stack
# handed on by alias; strings of the C library's, and cut from another.
my @PROGRAMS = ( [ 'every tag', <<'P' ], [ 'a variable on the stack', <<'P2' ], [ 'strings from elsewhere', <<'P3' ] );
use v5.42;
use feature 'class'; no warnings;
class P { field $n :param; field @l = (1, 2); method n { return $n . "/@l" } }
our $g = "pkg";
my @a = ( 1, "two", 3.5 );
my %h = ( a => [ 1, 2 ], b => { c => 3 } );
my $c = do { my $k = 5; sub ($x) { $k += $x; return $k } };
$_ .= "!" for @a;
my $s = join ",", map { "$_=" . ref $h{$_} } sort keys %h;
$s .= substr( "abcdef", 1, 3 ) . uc("x") . sprintf( "%05.2f", 3.14159 ) . ( $s =~ s/a/b/gr );
sub set { $_[0] = "set" }
set( $a[1] );
set( $h{new} );
local $g = "loc";
print "@a $s ", $c->(2), $c->(3), " ", P->new( n => 7 )->n, " $h{new} $g ", ref \"abc", "\n";
P
use v5.42;
my $x = 1;
my $y = "ab";
for my $e ($x) { $x .= "a"; print "$e\n" }
sub add { $_[0] .= $_[1]; return }
add( $y, "c" );
print join( ",", map { $y =~ s/a/z/; $_ } $y ), "\n";
P2
use v5.42;
my $s = "word";
my $last = chop $s;
my $z = "az9";
$z++;
my $c = "Zz";
$c++;

my $e = $ENV{HOME};
open my $f, "<", "/nonexistent/x" or $e .= " $!";
my @g = glob("/et[c]");
my @r = ( "x" .. "ab" );
my $n = "12abc";
{ no warnings; $n = int($n); }
my $long = "x" x 40;
for my $bad ( "short", $long ) { eval { my @l = $bad->@*; print "@l"; }; print $@ }
sub yes { 1 }
my $name = "main::yes";
print "$s $last $z $c $e @g @r $n ", ( defined &$name ? "d" : "u" ), " @ARGV\n";
P3
for my $program (@PROGRAMS) {
    my ( $name, $src ) = @$program;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    # (a process each: the mode is read once in one)
    my $run = "$^X -Ilib -It/lib -MChalk::CodeGen::Harness::TapDiff -e "
        . q{'local ( @ARGV, $/ ) = Chalk::CodeGen::Harness::TapDiff->ll_of($ARGV[0]); print <>'} . " $pl";
    my %ll;
    for my $on ( 0, 1 ) {
        local $ENV{CHALK_T2_CHECK_HEAP} = $on;
        $ll{$on} = qx($run);
        open my $o, '>:raw', "$pl.$on.ll" or die;
        print $o $ll{$on};
        close $o;
    }
    my $want = qx($^X $pl one two);
    is( scalar qx($LLI $pl.0.ll one two 2>&1), $want, "$name: unchecked, it runs as perl runs it" );
    is( scalar qx($LLI $pl.1.ll one two 2>&1), $want, "$name: checked, too" );
    unlike( $ll{0}, qr/heap check/, "$name: off, the check is not in the program" );
    like( $ll{1}, qr/heap check/, "$name: on, it is" );
    unlink "$pl.0.ll", "$pl.1.ll";
}

done_testing;
