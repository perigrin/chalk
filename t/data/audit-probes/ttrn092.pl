print join("|", split(" ", "  a  b c ")), " ", join("|", split(/ /, " a b")), " ", join("|", split(/(,)/, "a,b")), " ", join("|", split(/,/, "a,b,c", 2)), "\n";
