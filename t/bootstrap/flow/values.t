# ABOUTME: Chalk::IR::Analysis::Flow on small programs: the type of what a probe is given, from
# ABOUTME: constants, operators and control, whatever the order of the work.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs probed);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# gives(TYPE, NAME, SOURCE): the one probe of the program is given a value of that type.
my sub gives ( $type, $name, $source ) {
    my $graphs = graphs( wire_of("use v5.42; no warnings;\n$source\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $at     = probed( $graphs, $flow )->{0} // die "$name: no probe\n";
    is( $flow->joined( map { $_->@* } @$at )->text, $type, $name );
}
my $some = 'my $c = $ARGV[0];';    # (a value no analysis knows)

gives( 'Int',              'a constant',                 'main::PROBE(0, 60 * 60);' );
gives( 'Int|Undef',        'two arms meet',              "$some my \$x; if (\$c) { \$x = 1 } main::PROBE(0, \$x);" );
gives( 'ArrayRef|Int',     'and keep both',              "$some my \$x = 1; if (\$c) { \$x = [] } main::PROBE(0, \$x);" );
gives( 'ArrayRef|Int',     'a loop goes round again',    "my \$x = 1;\nfor my \$t (1, 2) {\nmain::PROBE(0, \$x);\n\$x = [];\n}" );
gives( 'Inf|Int',          'a counter may reach Inf',    "$some my \$n = 0; while (\$c > \$n) { \$n = \$n + 1 } main::PROBE(0, \$n);" );
gives( 'Inf|Int',          'so may one that ++ makes',   "$some my \$n = \$c ? 1 : 2; \$n++; main::PROBE(0, \$n);" );
gives( 'Inf|Num',          'Int and Num',                "$some my \$n = \$c ? 1 : 2; main::PROBE(0, \$n + 1.5);" );
gives( 'Inf|NaN|Num',      'a sum of text',              "$some my \$n = \$c ? 1 : 'abc'; main::PROBE(0, \$n + 1);" );
gives( 'Inf|Int',          'undef is read as 0',         "$some my \$n = \$c ? 1 : undef; main::PROBE(0, \$n + 1);" );
gives( 'Inf|NaN|Num',      'any power',                  "$some my \$n = \$c ? 1 : 2; main::PROBE(0, 2 ** \$n);" );
gives( 'Int',              'integer division keeps Int', "use integer; $some my \$n = \$c ? 1 : 2.5; main::PROBE(0, \$n / 2);" );
gives( 'Str',              'a string is joined',         "$some my \$n = \$c ? 1 : 2; main::PROBE(0, \"n\$n\");" );
gives( 'Boolean',          'a comparison',               "$some my \$n = \$c ? 1 : 2; main::PROBE(0, \$n == 2);" );
gives( 'Boolean|Undef',    'what print gives',           "my \$n = print ''; main::PROBE(0, \$n);" );
gives( 'Boolean|Undef',    '...as an arm, too',          "$some main::PROBE(0, \$c eq 'a' && say 'b');" );
gives( 'Scalar',           '...but a tied handle: any',  "package T { sub TIEHANDLE { bless [], shift } sub PRINT { 'c' } } tie *STDOUT, 'T'; my \$n = print ''; main::PROBE(0, \$n);" );
gives( 'Boolean',          'and its opposite',           "$some main::PROBE(0, !\$c);" );
gives( 'Int',              '// drops Undef',             "$some my \$n = \$c ? 1 : undef; main::PROBE(0, \$n // 5);" );
gives( 'Int|Undef',        '&& keeps what is false',     "$some my \$n = \$c ? 1 : undef; main::PROBE(0, \$n && 5);" );
gives( 'Num',              '|| gives either side',       "$some my \$n = \$c ? 1 : undef; main::PROBE(0, \$n || 2.5);" );
gives( 'Int',              'an arm that is not reached', "my \$r = []; $some my \$x = 1; if (!\$r) { \$x = 'abc' } main::PROBE(0, \$x);" );
gives( 'Int|Undef',        'length of undef is undef',   "$some my \$n = \$c ? 'abc' : undef; main::PROBE(0, length \$n);" );
gives( 'CodeRef|HashRef',  'references',                 "$some main::PROBE(0, \$c ? {} : sub { 1 });" );
gives( 'Int',              'after a die nothing comes',  "$some my \$x = 1; if (\$c) { \$x = []; die } main::PROBE(0, \$x);" );

gives( 'None',             'what is never reached',      "die;\nmain::PROBE(0, 1);" );
gives( 'Str',              'text and text is text',      "$some my \$n = \$c ? 'a' : 'b'; main::PROBE(0, \$n |. 'c');" );
gives( 'Int',              'nor after an exit',          "$some my \$x = 1;\nif (\$c) { \$x = []; exit 3 }\nmain::PROBE(0, \$x);" );
gives( 'Int',              'an undef() comes back',      "$some my \$y = 2;\nundef \$y;\nmain::PROBE(0, 1);" );
gives( 'Int',              'and so does a lock',         "$some my \$y = 2;\nlock \$y;\nmain::PROBE(0, 1);" );

my $see = 'main::PROBE(0, $x);';
gives( 'Str',              'integer negation keeps text', "use integer; $some my \$x = -(\$c ? 1 : 'abc');\n$see" );
# --- chop and chomp write the text that is left
gives( 'Str',      'chop leaves text',                "my \$x = 1; chop \$x;\n$see" );
gives( 'Undef',    '... but undef as it is',          "my \$x; chop \$x;\n$see" );
gives( 'ArrayRef|Str', 'chomp leaves what has no end of line', "my \$x = []; chomp \$x;\n$see" );
# --- a choice whose condition is one of its values
gives( 'False|Int', 'the condition, where it is false', "my \$n = 0+\@ARGV; my \$c = \$n > 3; my \$x = \$c ? 1 : \$c;\n$see" );

done_testing;
