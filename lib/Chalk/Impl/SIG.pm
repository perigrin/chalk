# ABOUTME: %SIG's metaobject: the handler table warn and die ask (__WARN__, __DIE__), answering
# ABOUTME: the container protocol; compiled into a program by chalk (Chalk::Impl), not a tie.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# A handler is stored and fetched by its name; a signal's is kept like any
# value (a signal being raised is not chalk's: kill and alarm are refused).
# Which signals the system has is the system's: a question that needs that
# list stops the program by name.
class Chalk::Impl::SIG {
    field %handler;

    method FETCH ($key) { return $handler{$key} }

    method STORE ($key, $value) { $handler{$key} = $value; return }

    # perl's %SIG holds every signal's name from the start; __WARN__ and
    # __DIE__ only once set.
    method EXISTS ($key) {
        return true if exists $handler{$key};
        return false if $key eq '__WARN__' || $key eq '__DIE__';
        return refuse("an exists of the signal $key in %SIG (which signals there are is the system's)");
    }

    method DELETE ($key) { return delete $handler{$key} }

    method CLEAR () { return refuse('%SIG emptied or assigned whole') }

    method FIRSTKEY () { return refuse("the keys of %SIG (which signals there are is the system's)") }

    method NEXTKEY ($last) { return refuse("the keys of %SIG (which signals there are is the system's)") }

    # refuse($why): a question chalk does not answer, stopped by name at run time.
    sub refuse ($why) {
        print STDERR "chalk: refused at run time: $why\n";
        exit 255;
    }
}

1;
