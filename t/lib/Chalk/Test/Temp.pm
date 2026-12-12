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
        my $path = $class->_free($suffix);
        open my $fh, '+>', $path or die "Chalk::Test::Temp: $path: $!\n";
        return ( $fh, $path );
    }

    # dir() -> a new directory in the run directory.
    sub dir ($class) {
        my $path = $class->_free('');
        mkdir $path or die "Chalk::Test::Temp: $path: $!\n";
        return $path;
    }

    # _free($suffix) -> a path in the run directory nothing has: the process,
    # a count and a random part, and the next count while that is taken. The
    # run removes nothing until it ends, pids come round again over thousands
    # of probes, and a harness may seed rand the same each time (the audit
    # probes lost 3371 answers to "File exists").
    sub _free ( $class, $suffix ) {
        my $root = $class->root;
        my $r    = int( rand 1e9 );
        while (1) {
            $n = $n + 1;
            my $path = "$root/t$$-$n-$r$suffix";
            return $path unless -e $path;
        }
    }
}

1;
