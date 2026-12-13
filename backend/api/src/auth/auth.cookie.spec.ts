import { readCookie } from './auth.cookie';

describe('readCookie', () => {
  it('empty or missing header → undefined', () => {
    expect(readCookie(undefined, 'zeus_rt')).toBeUndefined();
    expect(readCookie('', 'zeus_rt')).toBeUndefined();
  });

  it('finds the cookie among several, exact name only', () => {
    expect(readCookie('a=1; zeus_rt_x=2; zeus_rt=abc-_9; b=3', 'zeus_rt')).toBe('abc-_9');
    expect(readCookie('a=1;b', 'zeus_rt')).toBeUndefined();
  });

  it('strips quotes, keeps "=" inside the value', () => {
    expect(readCookie('zeus_rt="tok"', 'zeus_rt')).toBe('tok');
    expect(readCookie('zeus_rt=a=b', 'zeus_rt')).toBe('a=b');
  });
});
