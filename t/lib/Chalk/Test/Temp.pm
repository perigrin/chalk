# ABOUTME: The one place a test makes temporary files: ->file($suffix) and ->dir, under the run
# ABOUTME: directory $CHALK_TEST_TMP (else $TMPDIR/chalk-test-<uid>); the harness removes it, not the test.
use v5.42.0;
use utf8;
use experimental 'class';

# WHY NOT File::Temp. Chalk compiles its own t/**, and File::Temp brings in
# Carp, Symbol and File::Spec: heredocs, globs and string-built symbols,
# outside chalk's subset. The tests need a fresh name and a handle, nothing
# more. WHY NO CLEANUP HERE: removing at exit takes an END block or a
# destructor, neither of which chalk compiles; the harness (tools/gates.sh)
# sets $CHALK_TEST_TMP to a directory of the run and removes it after.
class Chalk::Test::Temp {
    my $n = 0;

    # root() -> the run directory, made if it is not there.
    sub root ($class) {
        my $r = $ENV{CHALK_TEST_TMP} // ( $ENV{TMPDIR} // '/tmp' ) . "/chalk-test-$<";
        mkdir $r unless -d $r;
        die "Chalk::Test::Temp: cannot make $r: $!\n" unless -d $r;
        return $r;
    }

    # file($suffix) -> ($fh, $path): a new file in the run directory, open
    # for reading and writing.
    sub file ( $class, $suffix = '' ) {
        my $path = $class->root . '/' . $class->_name . $suffix;
        open my $fh, '+>', $path or die "Chalk::Test::Temp: $path: $!\n";
        return ( $fh, $path );
    }

    # dir() -> a new directory in the run directory.
    sub dir ($class) {
        my $path = $class->root . '/' . $class->_name;
        mkdir $path or die "Chalk::Test::Temp: $path: $!\n";
        return $path;
    }

    # (the process and a count: unique within a run; a stale one from an
    # earlier run of the same pid is written over)
    sub _name ($class) {
        $n = $n + 1;
        return "t$$-$n-" . int( rand 1e9 );
    }
}

1;
