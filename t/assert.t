#!perl

use utf8;
use 5.018;
use strict;
use warnings;

use lib qw(lib);
use Sidef;
use Test::More;

plan tests => 18;

my $code = <<'SIDEF';
local Num!PREC = 32
var x = 2
var out = []
try {
    assert_eq(x + 1,
        5, "values differ")
} catch { |e| out << e }
try { assert(x > 5) } catch { |e| out << e }
try { assert_ne(x, 2) } catch { |e| out << e }
try {
    die("multi",
        "line")
} catch { |e| out << e }
out << "%s".sprintf(1/3)
out << (1/3 -> commify)
out << Num.pi.to_s
out.join("\x{1}")
SIDEF

foreach my $level (0 .. 2) {

    my $sidef = Sidef->new(opt => {O => $level}, name => 'test.sf');
    my @out   = split(/\x{1}/, "" . $sidef->execute_code($code));

    is($out[0], "assert_eq(x + 1, 5, \"values differ\") failed at test.sf line 5\n  message: values differ\n  left:    3\n  right:   5", "-O$level: assert_eq");
    is($out[1], "assert(x > 5) failed at test.sf line 8\n  value:   false", "-O$level: assert");
    is($out[2], "assert_ne(x, 2) failed at test.sf line 9\n  left:    2\n  right:   2", "-O$level: assert_ne");
    like($out[3], qr/^multiline at test\.sf line 11\b/, "-O$level: die");
    is_deeply([@out[4, 5]], ['0.33333333', '0.33333333'], "-O$level: rationals as strings");
    is($out[6], '3.1415927', "-O$level: floats use the run-time precision");
}
