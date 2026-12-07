use v5.38; use experimental 'class'; class C { field $n :param; field @log; ADJUST { push @log, "adj$n" } method log { join ",", @log, scalar @log } } say C->new(n => 2)->log;
