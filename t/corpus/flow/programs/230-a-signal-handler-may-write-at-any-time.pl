# a signal handler may write at any time
use v5.44;
our $g = 1;
$SIG{USR1} = sub { $g = undef };
if (defined $g) {
    kill USR1 => $$;
    #~ $g  Int | Undef
}
