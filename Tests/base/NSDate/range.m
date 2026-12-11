#import "Testing.h"
#import <Foundation/NSArchiver.h>
#import <Foundation/NSAutoreleasePool.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSKeyedArchiver.h>
#include <float.h>
#include <math.h>
#include <string.h>

/* Bit-for-bit, so that -0.0 is told apart from 0.0. */
static BOOL
same(double a, double b)
{
  return memcmp(&a, &b, sizeof a) == 0;
}

int main()
{
  NSAutoreleasePool	*arp = [NSAutoreleasePool new];
  double		exact[] = {0.0, -0.0, DBL_TRUE_MIN, DBL_MIN, 1e-300,
    0x1p-145, 0x1p-144, 0x1p-16, 1.0, 2.0, -978307200.0};
  double		huge[] = {0x1p112, 1e34, FLT_MAX, 1e40, DBL_MAX, HUGE_VAL};
  NSDate		*d0;
  NSDate		*n0;
  NSDate		*d1;
  NSDate		*d2;
  unsigned		i;

  START_SET("NSDate interval range")

  for (i = 0; i < sizeof(exact) / sizeof(*exact); i++)
    {
      NSDate	*d;
      NSDate	*k;
      NSDate	*a;

      d = [NSDate dateWithTimeIntervalSinceReferenceDate: exact[i]];
      k = [NSKeyedUnarchiver unarchiveObjectWithData:
	[NSKeyedArchiver archivedDataWithRootObject: d]];
      a = [NSUnarchiver unarchiveObjectWithData:
	[NSArchiver archivedDataWithRootObject: d]];
      PASS(same([d timeIntervalSinceReferenceDate], exact[i]),
	"interval %a is kept", exact[i]);
      PASS(same([k timeIntervalSinceReferenceDate], exact[i]),
	"interval %a survives keyed archiving", exact[i]);
      PASS(same([a timeIntervalSinceReferenceDate], exact[i]),
	"interval %a survives archiving", exact[i]);
    }

  d0 = [NSDate dateWithTimeIntervalSinceReferenceDate: 0.0];
  n0 = [NSDate dateWithTimeIntervalSinceReferenceDate: -0.0];
  d1 = [NSDate dateWithTimeIntervalSinceReferenceDate: 1.0];
  d2 = [NSDate dateWithTimeIntervalSinceReferenceDate: 2.0];
  PASS(![d0 isEqual: d2] && ![d2 isEqual: d0],
    "the reference date is not two seconds after it");
  PASS([d0 compare: d1] == NSOrderedAscending,
    "the reference date is before one second after it");
  PASS([d0 isEqual: n0] && [n0 isEqual: d0] && [d0 hash] == [n0 hash],
    "0 and -0 are the same date");
  PASS_EQUAL([NSDate dateWithTimeIntervalSince1970: 978307200.0], d0,
    "the reference date from a 1970-based interval");
  PASS_EQUAL([NSDate dateWithString: @"2001-01-01 00:00:00 +0000"], d0,
    "the reference date parsed from a string");

  for (i = 0; i < sizeof(huge) / sizeof(*huge); i++)
    {
      NSDate	*f = [NSDate dateWithTimeIntervalSinceNow: huge[i]];
      NSDate	*p = [NSDate dateWithTimeIntervalSinceReferenceDate: -huge[i]];

      PASS([f compare: [NSDate distantFuture]] != NSOrderedAscending,
	"now + %g is not before distantFuture", huge[i]);
      PASS([p compare: [NSDate distantPast]] != NSOrderedDescending,
	"-%g is not after distantPast", huge[i]);
      PASS([f timeIntervalSinceNow] > 0.0,
	"now + %g is in the future", huge[i]);
#if	GS_SIZEOF_VOIDP == 8
      /* 32-bit builds clamp dates to distantPast and distantFuture. */
      PASS(same([[NSDate dateWithTimeIntervalSinceReferenceDate: huge[i]]
	timeIntervalSinceReferenceDate], huge[i]),
	"interval %g is kept", huge[i]);
#endif
    }

  END_SET("NSDate interval range")

  [arp release];
  return 0;
}
