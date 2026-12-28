# ABOUTME: A container's last drop gives up what it holds: an array's elements, a hash's keys and values, a
# ABOUTME: cell's value, a closure's cells, an alias's container. Called straight from a small .ll.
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

# left($body) -> 'KIND=N ...' of the blocks still there after $body, whose %b is a boxed string it owns one count of
my $B = <<'L';
  %c = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @lit, i64 0, i64 0), i64 2)
  %s = call %Str @t2_concat(%Str %c, %Str %c)
  %b = call %Slot @t2_box_str(%Str %s)
L
sub left ($body) {
    my ( $out, $said, $exit ) = ran( $B . $body )->@*;
    return "exit $exit: $said" if $exit;
    return join ' ', map { s/ blocks /=/r } $said =~ /^heap: (.+? blocks \d+)/mg;
}
my $A = "  %a = call %Array* \@t2_new_array()\n  %as = call %Slot \@t2_aref(%Array* %a)\n  call void \@t2_apush(%Array* %a, %Slot %b)\n";
my $H = "  %h = call %Slot \@t2_hnew()\n  call void \@t2_hset(%Slot %h, %Str %c, %Slot %b)\n";
my $GIVE_B = "  call void \@t2_drop(%Slot %b)\n";
my $GIVE_A = "  call void \@t2_drop(%Slot %as)\n";
my $GIVE_H = "  call void \@t2_drop(%Slot %h)\n";

is( left( $A . $GIVE_B ), 'string=1 boxed string=1 array=1 elements=1', 'an array keeps its element' );
is( left( $A . $GIVE_B . $GIVE_A ), '', "...and gives it up at its own end" );
is( left( $A . $GIVE_A ), 'string=1 boxed string=1', 'an element someone else has too is kept' );
is( left( $H . $GIVE_B . $GIVE_H ), '', "a hash, its key and its value" );
is( left( $H . "  call i1 \@t2_hexists(%Slot %h, %Str %s)\n" . $GIVE_B . $GIVE_H ), '', '...and its index' );
is( left( $A . $H . "  call void \@t2_hset(%Slot %h, %Str %s, %Slot %as)\n" . $GIVE_A . $GIVE_B . $GIVE_H ), '', 'an array in a hash' );
is( left( "  %f = call %Slot \@t2_fresh(%Slot %b)\n" . $GIVE_B . "  call void \@t2_drop(%Slot %f)\n" ), '', "a cell's value" );
is( left( <<'L' . $GIVE_B ), '', "a closure, its cells, their values" );
  %k = call %Slot* @t2_cell_new()
  call void @t2_cell_set(%Slot* %k, %Slot %b)
  %e = call %Slot** @t2_env_new(i64 1)
  call void @t2_env_set(%Slot** %e, i64 0, %Slot* %k)
  %k8 = bitcast %Slot* %k to i8*
  call void @t2_drop_ptr(i8* %k8, i64 6)
  %code = call %Slot @t2_code_new(i8* null, %Slot** %e)
  %e8 = bitcast %Slot** %e to i8*
  call void @t2_drop_ptr(i8* %e8, i64 7)
  call void @t2_drop(%Slot %code)
L
is( left( $A . "  %l = call %Slot \@t2_elv_a(%Array* %a, i64 0)\n" . $GIVE_B . $GIVE_A . "  call void \@t2_drop(%Slot %l)\n" ), '', "an element's alias keeps its array" );
is( left( $H . "  %l = call %Slot \@t2_elv_h(%Slot %h, %Str %s)\n" . $GIVE_B . $GIVE_H . "  call void \@t2_drop(%Slot %l)\n" ), '', "...a hash's too, and its key" );
is( left( $H . "  %l = call %Slot \@t2_hlocal(%Slot %h, %Str %c, i1 1)\n  %p = alloca %Slot\n  store %Slot %l, %Slot* %p\n  call void \@t2_hlocal_end(%Slot* %p)\n" . $GIVE_B . $GIVE_H ), '', "an element localized" );

# WHAT A STORE OVERWRITES is given up; what is taken out moves.
is( left( $A . "  call void \@t2_aset(%Array* %a, i64 0, %Slot zeroinitializer, i8* null, i64 0)\n" . $GIVE_B . $GIVE_A ), '', 'an element overwritten' );
is( left( $A . "  call void \@t2_aset(%Array* %a, i64 0, %Slot %b, i8* null, i64 0)\n" . $GIVE_B . $GIVE_A ), '', '...by itself' );
is( left( $H . "  call void \@t2_hset(%Slot %h, %Str %c, %Slot %h)\n  call void \@t2_hset(%Slot %h, %Str %c, %Slot %b)\n" . $GIVE_B . $GIVE_H ), '', "a hash's value, overwritten" );
for my $take (qw(ashift apop)) {
    is( left( $A . "  %x = call %Slot \@t2_$take(%Array* %a)\n" . $GIVE_B . $GIVE_A . "  call void \@t2_drop(%Slot %x)\n" ), '', "$take moves its element out" );
}
is( left( $H . "  %x = call %Slot \@t2_hdelete(%Slot %h, %Str %c)\n" . $GIVE_B . $GIVE_H . "  call void \@t2_drop(%Slot %x)\n" ), '', "delete moves its value out" );
is( left( $A . "  call void \@t2_aassign(%Array* %a, %Array* %a)\n" . $GIVE_B . $GIVE_A ), '', 'an array assigned itself' );
is( left( $A . "  call void \@t2_aset_len(%Array* %a, i64 -1)\n" . $GIVE_B . $GIVE_A ), '', 'an array cut short' );
is( left( $A . "  %new = call %Array* \@t2_new_array()\n  call void \@t2_apush(%Array* %new, %Slot %b)\n  %x = call %Array* \@t2_asplice(%Array* %a, i64 0, i64 1, %Array* %new, i1 0, i8* null, i64 0)\n  %x8 = bitcast %Array* %x to i8*\n  call void \@t2_drop_ptr(i8* %x8, i64 3)\n  %n8 = bitcast %Array* %new to i8*\n  call void \@t2_drop_ptr(i8* %n8, i64 3)\n" . $GIVE_B . $GIVE_A ), '', 'a splice' );

# A CHAIN is given up without recursion; an address read as a number keeps its value for good.
is( left( $GIVE_B . <<'L' ), '', 'a million cells, each holding the next' );
  br label %loop
loop:
  %i = phi i64 [ 0, %0 ], [ %i2, %loop ]
  %top = phi %Slot [ zeroinitializer, %0 ], [ %n, %loop ]
  %n = call %Slot @t2_fresh(%Slot %top)
  call void @t2_drop(%Slot %top)
  %i2 = add i64 %i, 1
  %more = icmp slt i64 %i2, 1000000
  br i1 %more, label %loop, label %done
done:
  call void @t2_drop(%Slot %n)
L
is( left( $A . "  %x = call %Slot \@t2_referent_address(%Slot %as)\n" . $GIVE_B . $GIVE_A ), 'string=1 boxed string=1 array=1 elements=1', 'refaddr($x): its array is never freed' );
is( left( $A . "  %x = call %Str \@t2_ref_str(%Slot %as)\n  call void \@t2_drop_str(%Str %x)\n" . $GIVE_B . $GIVE_A ), 'string=1 boxed string=1 array=1 elements=1', '..."$x" too' );

done_testing;
