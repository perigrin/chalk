# ABOUTME: No code in lib/ or Test::Chalk reads @_ (signatures only: no `@_`, `$_[N]`, bare shift/pop,
# ABOUTME: `&f;` or `goto &f`), every sub, named or not, has a signature, and none runs a string eval; comments and pod aside.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Find;

# WHY. Chalk lib is classes only, signatures only (owner). A sub that reads
# its arguments through @_ hides its arity from the reader and from chalk,
# which compiles its own lib; a string eval is code chalk cannot see at all.
# The scan is a heuristic, not a parser: it drops pod, everything after
# __END__, heredoc bodies, comments and the insides of quoted strings and
# patterns (the runtime's LLVM IR is one long q-string), but for the @_ a
# "..." or a qq reads, then looks at what is left. The string patterns are unrolled: a (?:a|b)* over the runtime's
# 8000-line string passes perl's recursion limit and matches nothing.

# The text of a file with what is not code blanked out (newlines kept, so a
# hit still names its line).
sub code_of ($text) {
    my $blank = sub ($s) { $s =~ tr/\n//cdr };
    my $read  = sub ($s) { join ' ', '', $s =~ /(?<!\\)(\@_(?!\w)|\$_\[)/g };    # (what a string interpolates)
    $text =~ s/^__(?:END|DATA)__\b.*\z//ms;
    $text =~ s/(^=[a-zA-Z].*?(?:^=cut\b[^\n]*|\z))/$blank->($1)/gmse;

    # heredoc bodies
    my @out;
    my $until;
    for my $l ( split /^/, $text ) {
        if ( defined $until ) {
            $until = undef if $l =~ /^\s*\Q$until\E\s*$/;
            push @out, "\n";
            next;
        }
        # (a bare marker takes no space: "perl's << and >>" in the IR is none)
        $until = $2 // $3 if $l =~ /<<~?\s*(["'])([A-Za-z_]\w*)\1|<<~?([A-Za-z_]\w*)/;
        push @out, $l;
    }
    $text = join '', @out;

    # comments and quoted strings, leftmost first, so a # in a string and a
    # quote in a comment are each taken by what holds them
    $text =~ s{
        ( (?<![\$\@\\]) \#[^\n]* )
      | ( ' [^'\\]* (?:\\.[^'\\]*)* ' )
      | ( " [^"\\]* (?:\\.[^"\\]*)* " )
      | ( (?: \b q[qwr]? | \b m | (?<=~) ) \s*
          (?: \( [^()\\]*   (?:\\.[^()\\]*)*   \)
            | \{ [^{}\\]*   (?:\\.[^{}\\]*)*   \}
            | \[ [^\[\]\\]* (?:\\.[^\[\]\\]*)* \]
            | <  [^<>\\]*   (?:\\.[^<>\\]*)*   >
            | /  [^/\\]*    (?:\\.[^/\\]*)*    / ) )
    }{
        defined $1 ? '' : defined $2 ? "''" . $blank->($2) : defined $3 ? '""' . $read->($3) . $blank->($3)
            : 'q()' . ( substr( $4, 0, 2 ) eq 'qq' ? $read->($4) : '' ) . $blank->($4)
    }gsex;
    return $text;
}

my %forbidden = (
    'reads @_'        => qr/\@_(?!\w)|\$_\[|\$\#_\b/,
    'a bare shift or pop' => qr/(?<!->)(?<![\w\$\@%&])\b(?:shift|pop)\b\s*(?:;|\)|\}|,|\/\/|\|\||&&|\bor\b|\bif\b|\bunless\b|->|$)/m,
    '&f; or goto &f'  => qr/\bgoto\s*&|(?<![\\&\w])&\$?\w+(?:::\w+)*\s*;/,
    'a sub with no signature' => qr/(?<![\w\$\@%&>{-])(?:sub|method)\b(?!\s*=>)[^({;]*(?:\{|$)/m,
    'a string eval'   => qr/(?<![\w\$\@%>{])\beval\b(?!\s*(?:\{|=>|\}))/,
);

# The scan sees through what it must: each kind of code is caught, its look-alikes in
# comments, pod, strings and heredocs are not.
{
    my $hits = sub ($src) {
        my $c = code_of($src);
        return [ sort grep { $c =~ $forbidden{$_} } keys %forbidden ];
    };
    is_deeply( $hits->("sub f () { my (\$x) = \@_; }\n"),       ['reads @_'], 'my (...) = @_' );
    is_deeply( $hits->("sub f () { \$_[0] = 1 }\n"),            ['reads @_'], '$_[0]' );
    is_deeply( $hits->("sub f () { my \$x = shift; }\n"),       ['a bare shift or pop'], 'a bare shift' );
    is_deeply( $hits->("sub f () { shift->g }\n"),              ['a bare shift or pop'], 'shift->' );
    is_deeply( $hits->("sub f () { &g; }\n"),                   ['&f; or goto &f'], '&g;' );
    is_deeply( $hits->("sub f () { goto &g }\n"),               ['&f; or goto &f'], 'goto &g' );
    is_deeply( $hits->("sub f (\$x) { die \"no \$_[0]\" }\n"), ['reads @_'], '$_[0] in a string that interpolates' );
    is_deeply( $hits->("sub f (\$x) { die qq{no \@_} }\n"), ['reads @_'], '@_ in a qq' );
    is_deeply( $hits->("    sub f { 5 }\n"),                ['a sub with no signature'], 'a sub with no signature' );
    is_deeply( $hits->("sub f\n{\n    5 }\n"),              ['a sub with no signature'], '...its body on the next line' );
    is_deeply( $hits->("sub f () { 5 }\nmethod g (\$x) { my \$s = sub (\$y) { 5 } }\n"), [], 'signatures' );
    is_deeply( $hits->("my \$s = sub { 5 };\n"),             ['a sub with no signature'], 'a sub with no name' );
    is_deeply( $hits->("my \$s = method { 5 };\n"),          ['a sub with no signature'], 'a method with no name' );
    is_deeply( $hits->("my \%h = ( sub => {}, method => 1 ); \$h{sub}{x}; \$o->method; \$sub = {};\n"), [], 'sub and method as keys and names' );
    is_deeply( $hits->("eval \$code;\n"),                    ['a string eval'], 'eval $x' );
    is_deeply( $hits->("eval \"1\";\n"),                     ['a string eval'], 'eval "..."' );
    is_deeply( $hits->("eval qq{1};\n"),                     ['a string eval'], 'eval qq' );
    is_deeply( $hits->("my \$r = eval { 1 };\n"),            [], 'a block eval is fine' );
    is_deeply( $hits->("my \%h = ( eval => 1 ); \$h{eval}; \$x->eval_id;\n"), [], 'eval as a key or a name' );
    is_deeply( $hits->("my \$x = shift \@a; pop(\@b); \$o->shift;\n"), [], 'shift and pop of a named array' );
    is_deeply( $hits->("# my (\$x) = \@_; eval \$x\nmy \$x = 1;   # \$_[0]\n"), [], 'in comments' );
    is_deeply( $hits->("my \$s = '\@_ eval \$x'; my \$t = \"\\\$_[N]\"; my \@w = qw(shift pop);\n"), [], 'in strings' );
    is_deeply( $hits->("my \$ir = '\n; \@_ is an array\n  call \@_setjmp()\n';\n"), [], 'in a multi-line q-string (the runtime IR)' );
    is_deeply( $hits->("my \$h = <<~EOT;\n  \@_ \$_[0]\n  EOT\n"), [], 'in a heredoc' );
    is_deeply( $hits->("=pod\n\nmy (\$x) = \@_;\n\n=cut\n"), [], 'in pod' );
    is_deeply( $hits->("my \@_cfg = (); \$#a; \@{\$x};\n"),  [], 'a name that starts with _, $#' );
}

my @hits;
find( { no_chdir => 1, wanted => sub {
    return unless /\.pm\z/ && -f;
    open my $fh, '<:encoding(UTF-8)', $_ or die "$_: $!";
    my $code = code_of( do { local $/; <$fh> } );
    my $n = 0;
    for my $l ( split /\n/, $code, -1 ) {
        $n++;
        for my $what ( sort keys %forbidden ) {
            push @hits, "$File::Find::name:$n: $what: $l" if $l =~ $forbidden{$what};
        }
    }
} }, 'lib', 't/lib/Test/Chalk.pm' );
# (Test::Chalk too: every chalk test calls it, so chalk compiles it with each one)
is( scalar(@hits), 0, 'no code in lib or Test::Chalk reads @_, lacks a signature or runs a string eval' ) or diag join "\n", @hits;

done_testing;
