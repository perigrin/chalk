use feature 'current_sub'; my $f; $f = sub { __SUB__ == $f ? "same" : "diff" }; print $f->(), "\n";
