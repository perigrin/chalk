# ABOUTME: The runtime's counts, called straight from a small .ll: a string's last drop frees it, once; a
# ABOUTME: constant's count never changes; a freed one used again stops a checking program by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;
use Chalk::CodeGen::Harness::LLI;

my $LLI     = Chalk::CodeGen::Harness::LLI->lli;
my $RUNTIME = Chalk::Target::LLVM::Runtime->new( check => 1 );

# ran($body) -> [ STDOUT, STDERR with the heap report, exit ] of a program of $body
sub ran ($body) {
    my $program = join "\n", Chalk::Target::LLVM::Runtime::headed('@lit = private unnamed_addr constant [3 x i8] c"hi\00"'),
        'define i32 @main() {', $body, '  call void @t2_run_ends()', '  ret i32 0', '}';
    my ( $fh, $ll ) = Chalk::Test::Temp->file('.ll');
    print $fh $RUNTIME->reached($program), "\n", $program, "\n";
    close $fh;
    local $ENV{CHALK_T2_HEAP_REPORT} = 1;
    my $out = qx($LLI $ll 2>$ll.err);
    my $exit = $? >> 8;
    open my $err, '<', "$ll.err" or die $!;
    my $said = join '', readline $err;
    die $said if $said =~ /error:/;
    return [ $out, $said, $exit ];
}

my $MADE = <<'L';
  %c = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @lit, i64 0, i64 0), i64 2)
  %s = call %Str @t2_concat(%Str %c, %Str %c)
L
my $BOXED = $MADE . "  %b = call %Slot \@t2_box_str(%Str %s)\n";

my $r = ran($MADE);
like( $r->[1], qr/^heap: string blocks 1 /m, 'a string made and never dropped is there at the end' );
$r = ran( $MADE . "  call void \@t2_drop_str(%Str %s)" );
unlike( $r->[1], qr/^heap: string/m, 'dropped, it is not' );
$r = ran( $MADE . "  call void \@t2_dup_str(%Str %s)\n  call void \@t2_drop_str(%Str %s)\n  call void \@t2_print(%Str %s)" );
is( $r->[0], 'hihi', 'one count more, one drop: still there' );
like( $r->[1], qr/^heap: string blocks 1 /m, '...and counted' );

$r = ran($BOXED);
like( $r->[1], qr/^heap: boxed string blocks 1 /m, 'a boxed string never dropped' );
$r = ran( $BOXED . "  call void \@t2_dup(%Slot %b)\n  call void \@t2_drop(%Slot %b)\n  call void \@t2_drop(%Slot %b)" );
unlike( $r->[1], qr/^heap: (?:boxed )?string/m, "a box's last drop frees it and its bytes" );

$r = ran( $BOXED . "  %t = call %Str \@t2_slot_str_own(%Slot %b)\n  call void \@t2_drop(%Slot %b)\n  call void \@t2_print(%Str %t)\n  call void \@t2_drop_str(%Str %t)" );
is( $r->[0], 'hihi', "a box's string outlives it" );
unlike( $r->[1], qr/^heap: (?:boxed )?string/m, '...and is freed after' );
$r = ran("  %n = call %Slot \@t2_box_i64(i64 7)\n  %t = call %Str \@t2_slot_str_own(%Slot %n)\n  call void \@t2_drop_str(%Str %t)\n  call void \@t2_drop(%Slot %n)");
unlike( $r->[1], qr/^heap: string/m, "a number's string is its caller's to free" );

$r = ran( $MADE . "  call void \@t2_drop_str(%Str %c)\n  call void \@t2_drop_str(%Str %c)\n  call void \@t2_print(%Str %c)\n  call void \@t2_drop_str(%Str %s)" );
is( $r->[0], 'hi', 'a constant dropped twice is there' );
$r = ran("  call void \@t2_drop_str(%Str zeroinitializer)\n  call void \@t2_dup_str(%Str zeroinitializer)\n  call void \@t2_drop(%Slot zeroinitializer)");
is( $r->[2], 0, 'an empty string of no bytes, and undef: nothing to count' );

for my $again ( [ '@t2_drop_str(%Str %s)', $MADE ], [ '@t2_drop(%Slot %b)', $BOXED ] ) {
    $r = ran("$again->[1]  call void $again->[0]\n  call void $again->[0]");
    is( $r->[2], 255, "$again->[0] twice stops" );
    like( $r->[1], qr/^T2: heap check: /m, '...by name' );
}

done_testing;
