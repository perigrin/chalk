our $S = 'abc'; sub rs { $S } { local $S = $S; $S =~ s/b/B/; print rs(), " "; } print rs(), "\n";
