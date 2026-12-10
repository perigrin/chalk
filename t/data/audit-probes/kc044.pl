our @G = (1, 2); sub rg { "@G" } { local $G[1] = 'x'; $G[1] .= 'y'; print rg(), "|"; } print rg(), "\n";
