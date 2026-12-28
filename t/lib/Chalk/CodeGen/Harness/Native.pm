# ABOUTME: Builds a native binary from T2's .ll text with clang -O2 (at -O0 a sub's frame is
# ABOUTME: some hundred times the size, and the code half as fast).
use 5.42.0;
use feature 'class';
no warnings 'experimental::class';

use Chalk::Test::Temp;

class Chalk::CodeGen::Harness::Native {
    our $CLANG = $ENV{CLANG} // 'clang';

    # build($ll) -> the path of the binary, or it dies with clang's own words.
    sub build ( $class, $ll ) {
        my ( $fh, $bin ) = Chalk::Test::Temp->file('.bin');
        close $fh;
        my $said = qx($CLANG -O2 -Wno-override-module -o $bin $ll -lm -lcrypt 2>&1);
        die "clang could not build $ll:\n$said" if $?;
        return $bin;
    }
}
