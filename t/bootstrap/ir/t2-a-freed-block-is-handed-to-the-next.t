# ABOUTME: The runtime hands a freed block to the next allocation of its size, the last one freed first (memory
# ABOUTME: stage 6), and never to one of another size. A checking program uses none again.
use 5.42.0;
BEGIN { delete $ENV{CHALK_T2_CHECK_HEAP} }   # (a checking program hands no block on)
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;
use Chalk::CodeGen::Harness::LLI;

my $LLI     = Chalk::CodeGen::Harness::LLI->lli;
my $RUNTIME = Chalk::Target::LLVM::Runtime->new;

# ran($body) -> [ STDOUT, STDERR, exit ] of a program of $body
sub ran ($body) {
    my $program = join "\n", '@at = internal global [40 x i8*] zeroinitializer',
        'declare i32 @putchar(i32)', 'define i32 @main() {', $body, '  call void @t2_run_ends()', '  ret i32 0', '}';
    my ( $fh, $ll ) = Chalk::Test::Temp->file('.ll');
    print $fh $RUNTIME->reached($program), "\n", $program, "\n";
    close $fh;
    my $out = qx($LLI $ll 2>$ll.err);
    my $exit = $? >> 8;
    open my $err, '<', "$ll.err" or die $!;
    my $said = join '', readline $err;
    die $said if $said =~ /error:/;
    return [ $out, $said, $exit ];
}


# each($n, $body): $body for %i from 0 to $n - 1
my $loops = 0;
sub each_i ( $n, $body ) {
    my $k = ++$loops;
    return "  br label %from$k\nfrom$k:\n  br label %loop$k\nloop$k:\n  %i$k = phi i64 [ 0, %from$k ], [ %j$k, %loop$k ]\n"
        . ( $body =~ s/%(\w+)/%$1.$k/gr =~ s/%i\.$k\b/%i$k/gr )
        . "  %j$k = add i64 %i$k, 1\n  %more$k = icmp slt i64 %j$k, $n\n  br i1 %more$k, label %loop$k, label %out$k\nout$k:\n";
}
sub make ($size) { return "  %p = call i8* \@t2_alloc(i8 1, i64 $size)\n" }
my $KEEP = "  %a = getelementptr [40 x i8*], [40 x i8*]* \@at, i64 0, i64 %i\n  store i8* %p, i8** %a\n";
my $FREE = "  %a = getelementptr [40 x i8*], [40 x i8*]* \@at, i64 0, i64 %i\n  %p = load i8*, i8** %a\n  call void \@t2_free(i8* %p)\n";
# (y where the block made now is the one that was freed the i-th from last)
my $SAME = "  %r = sub i64 39, %i\n  %a = getelementptr [40 x i8*], [40 x i8*]* \@at, i64 0, i64 %r\n  %q = load i8*, i8** %a\n"
    . "  %is = icmp eq i8* %p, %q\n  %c = select i1 %is, i32 121, i32 110\n  call i32 \@putchar(i32 %c)\n";

sub again ( $size, $then ) { return each_i( 40, make($size) . $KEEP ) . each_i( 40, $FREE ) . each_i( 40, make($then) . $SAME ) }

my $r = ran( again( 200, 200 ) );
is( $r->[0], 'y' x 40, '40 blocks of 200 bytes: the last freed is the first made' ) or diag $r->[1];
$r = ran( again( 200, 196 ) );
is( $r->[0], 'y' x 40, 'and for a size that rounds to the same' );
$r = ran( again( 24, 300 ) );
is( $r->[0], 'n' x 40, 'one of another size is not handed over' );
$r = ran( again( 24, 24 ) );
is( $r->[0], 'y' x 40, 'small ones' );

# a block made longer goes to its new size's list
$r = ran( "  %p = call i8* \@t2_alloc(i8 1, i64 24)\n  %l = call i8* \@t2_realloc(i8 1, i8* %p, i64 440)\n  call void \@t2_free(i8* %l)\n"
    . "  %s = call i8* \@t2_alloc(i8 1, i64 24)\n  %m = call i8* \@t2_alloc(i8 1, i64 440)\n  call i8* \@memset(i8* %m, i32 7, i64 440)\n"
    . "  %x = icmp eq i8* %s, %l\n  %y = icmp eq i8* %m, %l\n  %cx = select i1 %x, i32 121, i32 110\n  %cy = select i1 %y, i32 121, i32 110\n"
    . "  call i32 \@putchar(i32 %cx)\n  call i32 \@putchar(i32 %cy)" );
is( $r->[0], 'ny', 'one made longer is handed on at its new size' ) or diag $r->[1];

$RUNTIME = Chalk::Target::LLVM::Runtime->new( check => 1 );
$r = ran( again( 200, 200 ) );
is( $r->[0], 'n' x 40, 'a checking program uses none again' ) or diag $r->[1];
done_testing;
