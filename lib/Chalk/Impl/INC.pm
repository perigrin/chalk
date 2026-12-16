# ABOUTME: %INC's metaobject: the module registry -- the modules the program loaded as chalk saw it
# ABOUTME: compile, and each built-in a require enters -- answering exists and truth, nothing more.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# A key's VALUE is a path, perl's file system's, not chalk's: T2 lets a
# program read one only as a truth (the builder refuses any other use), so
# FETCH answers 1 for a module loaded. A key the registry does not hold may
# still be loaded (by a module chalk did not follow): that question stops
# the program by name rather than answer "no" wrongly. A store or a delete
# fakes a load: stopped by name.
class Chalk::Impl::INC {
    # whole: the registry is all perl's %INC can hold (the program loads only
    # modules that load no other): a key not in it is no module loaded.
    field $whole :param;
    field $loaded :param = [];
    field %registry = map { ( $_ => true ) } $loaded->@*;   # (and what a require enters while the program runs)

    # enter($key): a require of a built-in module (strict, warnings) loads no
    # file and enters it here.
    method enter ($key) { $registry{$key} = true; return true }

    method EXISTS ($key) {
        return true if exists $registry{$key};
        return false if $whole;
        return refuse("whether $key is in %INC (a module chalk did not see loaded may be)");
    }

    method FETCH ($key) { return $self->EXISTS($key) ? 1 : undef }

    method STORE ($key, $value) { return refuse("a store into %INC (of $key: a load faked)") }

    method DELETE ($key) { return refuse("a delete from %INC (of $key: a load undone)") }

    method CLEAR () { return refuse('%INC emptied or assigned whole') }

    method FIRSTKEY () { return refuse("the keys of %INC (which modules perl loaded is not all chalk's)") }

    method NEXTKEY ($last) { return refuse("the keys of %INC (which modules perl loaded is not all chalk's)") }

    # refuse($why): a question chalk does not answer, stopped by name at run time.
    sub refuse ($why) {
        print STDERR "chalk: refused at run time: $why\n";
        exit 255;
    }
}

1;
