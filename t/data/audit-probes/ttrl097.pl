sub w { my @c = caller; $c[0] . ":" . $c[2] } print w(), "\n";
