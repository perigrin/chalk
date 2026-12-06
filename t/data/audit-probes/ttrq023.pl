sub hello { "hi @_" } my $n = "hello"; { no strict "refs"; print &$n(1), &{$n}(2), $n->(3), &{\&$n}(4), "\n" }
