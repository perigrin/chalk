our $G = 1; sub h { local $G = 2; return eval { die "e\n" if $G == 2; 1 } ? 'ok' : "err:$G" } print h(), " $G\n";
