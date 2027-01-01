# ABOUTME: Chalk::IR::Transform::Pi and Flow: in an arm of a test, what it tested has the type that the test leaves,
# ABOUTME: whether that is a value of its own or is read again from a variable, an element or a field.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs probed);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# gives($type, $what, $source): the probe of $source is given that.
my sub gives ( $type, $what, $source ) {
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$source\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $is     = $flow->joined( map { $_->[0] } probed( $graphs, $flow )->{0}->@* );
    is( $is->text, $type, $what );
    return;
}

# arms($test, $holds, $fails, $given): $x, that one of the values given is in, has the one type where the
# test holds and the other where it does not.
my sub arms ( $test, $holds, $fails, $given = 'undef, 0, 1.5, "a", [1], {}' ) {
    my $sub = "sub f (\$x) { if ($test) {\nHERE\n} else {\nTHERE\n} return }\nf(\$_) for $given;";
    gives( $holds, "$test holds", $sub =~ s/HERE/main::PROBE(0, \$x);/r =~ s/THERE//r );
    gives( $fails, "$test fails", $sub =~ s/THERE/main::PROBE(0, \$x);/r =~ s/HERE//r );
    return;
}

arms( 'defined $x',              'ArrayRef|HashRef|Str',           'Undef' );
arms( '!defined $x',             'Undef',                          'ArrayRef|HashRef|Str' );
arms( '$x',                      'ArrayRef|HashRef|Str',           'Str|Undef' );
arms( 'ref $x',                  'ArrayRef|HashRef',               'Str|Undef' );
arms( 'ref $x eq "ARRAY"',       'ArrayRef',                       'HashRef|Str|Undef' );
arms( 'ref $x ne "ARRAY"',       'HashRef|Str|Undef',              'ArrayRef' );
arms( 'builtin::reftype($x) eq "HASH"', 'HashRef',                 'ArrayRef|Str|Undef' );
arms( 'defined $x && !ref $x',   'Str',                            'ArrayRef|HashRef|Str|Undef' );
# (which side of an `or` held is not followed)
arms( '!defined $x || ref $x',   'ArrayRef|HashRef|Str|Undef',     'Str' );
arms( 'builtin::is_bool($x)',    'Boolean',                        'ArrayRef|Str', '!!0, !!1, "a", [1]' );
arms( 'builtin::blessed($x)',    'Blessed[Ref[Array]]',            'ArrayRef|Str|Undef', 'undef, "a", [1], (bless [], "A")' );
arms( 'defined builtin::blessed($x)', 'Blessed[Ref[Array]]',       'ArrayRef|Str|Undef', 'undef, "a", [1], (bless [], "A")' );
arms( 'ref $x eq ""',            'Str|Undef',                      'ArrayRef|HashRef' );

# the class of an object
my $classes = 'class P { method m { 1 } } class Q :isa(P) {} class R {} package H { sub m { 2 } }';
my $objects = 'undef, "R", P->new, Q->new, R->new, (bless {}, "H")';
my sub of_classes ( $test, $holds, $fails ) {
    my $sub = "$classes sub kind (\$x) { ref \$x }\nsub f (\$x) { if ($test) {\nHERE\n} else {\nTHERE\n} return }\nf(\$_) for $objects;";
    gives( $holds, "$test holds", $sub =~ s/HERE/main::PROBE(0, \$x);/r =~ s/THERE//r );
    gives( $fails, "$test fails", $sub =~ s/THERE/main::PROBE(0, \$x);/r =~ s/HERE//r );
    return;
}
of_classes( '$x isa P',         '(blessed)',                     '(blessed)|Blessed[Ref[Hash]]|Str|Undef' );
of_classes( 'ref $x eq "H"',    'Blessed[Ref[Hash]]',         '(blessed)|Str|Undef' );
of_classes( 'ref $x eq "P"',    '(blessed)',                    '(blessed)|Blessed[Ref[Hash]]|Str|Undef' );
# (either may be what failed)
of_classes( '$x && $x->can("m")', '(blessed)|(str)|Blessed[Ref[Hash]]', '(blessed)|Blessed[Ref[Hash]]|Str|Undef' );

of_classes( '$x isa HASH',      '(blessed)|Blessed[Ref[Hash]]', '(blessed)|Blessed[Ref[Hash]]|Str|Undef' );
of_classes( '$x isa OBJECT',    '(blessed)|Blessed[Ref[Hash]]', '(blessed)|Blessed[Ref[Hash]]|Str|Undef' );

# the names of the kinds of reference that are no array, hash or code, where the program has an object too
for my $name (qw(SCALAR REF LVALUE VSTRING)) {
    arms( qq{ref \$x eq "$name"}, 'ScalarRef', 'ScalarRef|Str|Undef', 'undef, "a", \$::n, \\$::n; my $o = bless {}, "H"' );
}
arms( 'ref $x eq "Regexp"',      'Regex',                          'Regex|Str|Undef', 'undef, "a", qr/a/; my $o = bless {}, "H"' );

# an object whose class is no package of the program, or is named 0
my $odd = 'undef, (bless [], "Zed"), (bless {}, "0")';
arms( '$x isa Zed',              'Blessed[Ref[Array]]|Blessed[Ref[Hash]]',    'Blessed[Ref[Hash]]|Undef', $odd );
arms( 'ref $x eq "Zed"',         'Blessed[Ref[Array]]',                       'Blessed[Ref[Hash]]|Undef', $odd );
arms( 'ref $x',                  'Blessed[Ref[Array]]|Blessed[Ref[Hash]]',    'Blessed[Ref[Array]]|Blessed[Ref[Hash]]|Undef', $odd );
arms( 'builtin::blessed($x)',    'Blessed[Ref[Array]]|Blessed[Ref[Hash]]',    'Blessed[Ref[Array]]|Blessed[Ref[Hash]]|Undef', $odd );
arms( 'defined builtin::blessed($x)', 'Blessed[Ref[Array]]|Blessed[Ref[Hash]]', 'Undef', $odd );
# (Yet may have parents that B::SoN does not tell of)
arms( '$x isa Zed',              'Blessed[Ref[Array]]|Blessed[Ref[Hash]]',    'Blessed[Ref[Hash]]', '(bless [], "Zed"), (bless {}, "Yet")' );
arms( 'ref $x eq "Zed"',         'Blessed[Ref[Array]]',                       'Blessed[Ref[Hash]]', '(bless [], "Zed"), (bless {}, "Yet")' );

# a value of its own, in the arms of a choice
gives( 'Int', 'where a ?: tests it',   "sub f (\$x) { my \$y = defined \$x ? \$x : 3;\nmain::PROBE(0, \$y);\n} f(\$_) for undef, 1;" );
gives( 'ArrayRef|Int', 'and an && in it', "sub f (\$x) { my \$y = ref \$x ? [\$x] : 3;\nmain::PROBE(0, \$y);\n} f(\$_) for {}, 1;" );
gives( 'Int', 'what is made of it there', "sub f (\$x) { my \$y = ref \$x ? \$x->[0] // 4 : 3;\nmain::PROBE(0, \$y);\n} f(\$_) for [2], 1;" );

# places: read again in the arm
my $h = 'my %h; $h{a} = 1 if @ARGV; ';
gives( 'Int', 'an element',            "$h if (defined \$h{a}) {\nmain::PROBE(0, \$h{a});\n}" );
gives( 'Int', 'and after another statement', "$h if (defined \$h{a}) { print 1; my \$y = \$h{a};\nmain::PROBE(0, \$y);\n}" );
gives( 'Int|Undef', 'not after a write to it', "$h if (defined \$h{a}) { \$h{a} = undef if \@ARGV > 2;\nmain::PROBE(0, \$h{a});\n}" );
gives( 'Int|Undef', 'nor after the arm',     "$h if (defined \$h{a}) { print 1 }\nmain::PROBE(0, \$h{a});" );
gives( 'Int', 'but where the other arm left', "sub f { $h return if !defined \$h{a};\nmain::PROBE(0, \$h{a});\n} f();" );
gives( 'Int', 'or died',                     "$h defined \$h{a} or die;\nmain::PROBE(0, \$h{a});" );
gives( 'Int', 'a variable that a closure has', "my \$x; my \$s = sub { \$x }; \$x = 1 if \@ARGV; if (defined \$x) {\nmain::PROBE(0, \$x);\n}" );
gives( 'Int|Undef', 'and after a call that writes it', "my \$x; my \$s = sub { \$x = undef }; \$x = 1 if \@ARGV; if (defined \$x) { \$s->();\nmain::PROBE(0, \$x);\n}" );
gives( 'Int', 'what an if declares',         "sub g { return \@ARGV ? 1 : undef } if (my \$v = g()) {\nmain::PROBE(0, \$v);\n}" );
gives( 'Str', 'the line a while reads',      "while (my \$l = <STDIN>) {\nmain::PROBE(0, \$l);\n}" );
gives( 'Int', 'on one turn of a loop',       "my \%h = (a => 1, b => undef); for my \$k (sort keys \%h) { next unless defined \$h{\$k};\nmain::PROBE(0, \$h{\$k});\n}" );

# an element and its position are one, and what is not there has no value
my $some = 'my @a = (@ARGV ? 1 : undef, "b"); push @a, [] if @ARGV > 1;';
gives( 'Int', 'the element that is shifted off',        "$some if (defined \$a[0]) { my \$y = shift \@a;\nmain::PROBE(0, \$y);\n}" );
gives( 'ArrayRef', 'the last of one that is as long',   "$some if (defined \$a[2]) { my \$y = pop \@a;\nmain::PROBE(0, \$y);\n}" );
gives( 'Str', 'and of one that is not',                 "$some if (!defined \$a[2]) { my \$y = pop \@a;\nmain::PROBE(0, \$y);\n}" );
gives( 'ArrayRef|Str', 'but not once it was pushed to', "$some if (!defined \$a[2]) { push \@a, [] if \@ARGV > 5; my \$y = pop \@a;\nmain::PROBE(0, \$y);\n}" );
# a hash that is made on the way where there is none
gives( 'Str', 'an element of an element',               "my \$r = { u => { n => 'a' } }; my \$s = sub { \$r->{u} = {} }; \$s->() if \@ARGV; if (defined \$r->{u}{n}) {\nmain::PROBE(0, \$r->{u}{n});\n}" );

# an operation that came back, as perl dies where its operand does not fit
my sub after ( $does, $type, $given ) {
    gives( $type, "after $does", "package K { sub m { 1 } }\nsub f (\$x) { $does;\nmain::PROBE(0, \$x);\nreturn }\nfor my \$v ($given) { eval { f(\$v) } }" );
    return;
}
my $all = 'undef, 1, "K", [1], {}, sub { 1 }, (bless [], "K")';
after( 'my @y = @$x',  'ArrayRef|Blessed[Ref[Array]]', $all );
after( 'my %y = %$x',  'Blessed[Ref[Array]]|HashRef',  $all );
after( '$x->()',       'Blessed[Ref[Array]]|CodeRef', $all =~ s/1, "K", //r );
after( '$x->m',        'Blessed[Ref[Array]]|Str', $all );
after( 'no strict "refs"; my @y = @$x', 'ArrayRef|Blessed[Ref[Array]]|CodeRef|HashRef|Str|Undef', $all );
gives( 'Blessed[Ref[Array]]', 'after bless, by another name too', "my \$x = []; my \$y = \$x; bless \$y, \$ARGV[0];\nmain::PROBE(0, \$x);" );
gives( 'ArrayRef|Blessed[Ref[Array]]', 'nor where it may not have run', "my \$x = []; bless \$x, 'K' if \@ARGV;\nmain::PROBE(0, \$x);" );
gives( 'ArrayRef|Undef', 'not where it may have died', "my \$x = \@ARGV ? [1] : undef; eval { my \@y = \@\$x; 1 };\nmain::PROBE(0, \$x);" );

# a pattern that only a number matches
gives( 'Str', "after $_", "my \$x = \$ARGV[0]; if (\$x =~ $_) {\nmain::PROBE(0, \$x);\n}" ) for '/^[0-9]+$/', '/\A-?\d+(?:\.\d+)?\z/a';
gives( 'Str|Undef', "not after $_", "my \$x = \$ARGV[0]; if (\$x =~ $_) {\nmain::PROBE(0, \$x);\n}" ) for '/^[0-9]*$/', '/^\d+$/m', '/[0-9]+$/';

# WHICH WAY IT CAME: a value that only one way to a merge can have brought says what the variables have as well
my sub came ( $type, $what, $source ) { gives( $type, $what, "use feature 'try'; my \$x = 1; $source" ); return }
came( 'ArrayRef', 'in a catch',             "try { \$x = []; die 1 if \@ARGV; \$x = 'a' } catch (\$e) {\nmain::PROBE(0, \$x);\n}" );
came( 'ArrayRef', 'where an eval failed',   "my \$ok = eval { \$x = []; die 1 if \@ARGV; \$x = 'a'; 1 }; if (!\$ok) {\nmain::PROBE(0, \$x);\n}" );
came( 'Str',      'where it came back',     "my \$ok = eval { \$x = []; die 1 if \@ARGV; \$x = 'a'; 1 }; if (\$ok) {\nmain::PROBE(0, \$x);\n}" );
came( 'HashRef',  'not before a later write', "my \$ok = eval { \$x = []; die 1 if \@ARGV; \$x = 'a'; 1 }; \$x = {}; if (!\$ok) {\nmain::PROBE(0, \$x);\n}" );
came( 'ArrayRef|Str', 'nor after the arms', "my \$ok = eval { die 2 if \@ARGV > 1; \$x = []; die 1 if \@ARGV; \$x = 'a'; 1 }; if (!\$ok) { print 1 }\nmain::PROBE(0, \$x);" );
came( 'Str', 'in a loop it is the last turn that counts', "for my \$n (1, 2) { my \$ok = eval { \$x = []; die 1 if \$n > 1; \$x = 'a'; 1 }; if (\$ok) { next if \$n > 1 } else { \$x = 2 }\nmain::PROBE(0, \$x); }" );

# one element, looked for and then read through a reference to it
gives( 'ArrayRef|Int', 'what a foreach is at, while the array grows', "my \@t = (1); for my \$n (\@t) { push \@t, [] if \@t < 3;\nmain::PROBE(0, \$n);\n}" );

# an arm that no value takes
gives( 'ArrayRef', 'what is never defined',  "sub f (\$x) { return defined \$x ? 'd' : [] } my \$y = f(undef);\nmain::PROBE(0, \$y);" );
gives( 'Str', 'and what always is',          "sub f (\$x) { return defined \$x ? 'd' : [] } my \$y = f(1);\nmain::PROBE(0, \$y);" );

subtest 'a variable that is written after its test is written, not what the test proved' => sub {
    for ( 'if ($v) { $v = "a" }', 'if ($@) { $@ = "a" }', 'eval { die "re:$@" if $@; }; print $@;', 'if ($_) { $_ = "a" } print $_;', 'for my $e (1, 2) { if ($g) { $g = $e } }' ) {
        my $graphs = Chalk::IR::Loader->untyped( wire_of("our (\$v, \$g); $_") );
        Chalk::IR::Transform::Pi->run($graphs);
        my @written = map { $_->inputs->[0]->operation } grep { $_->operation =~ /\A(?:Entry|Cell)Write\z/ } map { $_->nodes->@* } values %$graphs;
        is scalar( grep { $_ eq 'Pi' } @written ), 0, $_;
    }
};

# A package whose @ISA is known and does not lead to a class is out where the test for that class holds.
my sub of_two ( $test, $holds, $what, $more = '' ) {
    gives( $holds, $what, "package Fake { sub new { return bless {}, shift } } package Real { sub new { return bless [], shift } sub run { 1 } } $more
        package main; my \$x = \@ARGV ? Fake->new : Real->new; if ($test) {\nmain::PROBE(0, \$x);\n}" );
    return;
}
my ( $real, $both ) = ( 'Blessed[Ref[Array]]', 'Blessed[Ref[Array]]|Blessed[Ref[Hash]]' );
of_two( '$x isa Real',      $real, 'a class that one has no parent of' );
of_two( '$x->isa("Real")',  $real, '... asked by a method' );
of_two( '$x->can("run")',   $real, 'a method that one has none of' );
of_two( '$x isa Real',      $both, 'one that has it as its second parent',    'package Top { sub t { 1 } } package Fake { our @ISA = ("Top", "Real") }' );
of_two( '$x->can("run")',   $both, '... and its method',                      'package Top { sub t { 1 } } package Fake { our @ISA = ("Top", "Real") }' );
of_two( '$x isa Real',      $real, 'one that has two others',                 'package Top { sub t { 1 } } package Two { sub u { 1 } } package Fake { our @ISA = ("Top", "Two") }' );
of_two( '$x isa Real',      $both, 'one whose @ISA a sub may write',          'sub late { push @Fake::ISA, "Real" } late();' );
of_two( '$x->can("run")',   $both, 'a sub put there as the program runs',     '*Fake::run = sub { 1 };' );
of_two( '$x->can("run")',   $both, 'a constant is a sub',                     'package Fake { use constant run => 1 }' );
of_two( '$x->can("run")',   $real, '... of its own name alone',                'package Fake { use constant walk => 1 }' );
of_two( '$x->can("run")',   $both, 'an imported sub is one',                  'package Low { sub low { 1 } } package Fake { BEGIN { *run = \&Low::low } }' );
of_two( '$x->can("run")',   $both, 'a sub that is declared alone',            'package Fake { sub run; }' );
of_two( '$x->can("isa")',   $both, 'a method of every class' );
of_two( '$x->can("import")', $both, 'one that perl gives every class' );

done_testing;
