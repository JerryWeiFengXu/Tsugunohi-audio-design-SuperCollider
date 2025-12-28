s.boot;


~bell = Buffer.read(s, "audio/deskbell.aiff".resolveRelative);


~atm = Buffer.read(s, "audio/atm.mp3".resolveRelative);

~vocal = Buffer.read(s, "audio/vocal.wav".resolveRelative);


~highVocal = Buffer.read(s, "audio/highVocal.wav".resolveRelative);

~reverse = Buffer.read(s, "audio/reverse.wav".resolveRelative);

~scream = Buffer.read(s, "audio/horror-scream.wav".resolveRelative);

~kick = Buffer.read(s, "audio/k.wav".resolveRelative);



~footStep = Buffer.read(s, "audio/footstep.mp3".resolveRelative);

~glass = Buffer.read(s, "audio/broken-glass-.mp3".resolveRelative);

~heartBeat = Buffer.read(s, "audio/heartbeat.mp3".resolveRelative);

~clap = Buffer.read(s, "audio/clapping.wav".resolveRelative);

~scaryString = Buffer.read(s, "audio/scary_string.wav".resolveRelative);


s.makeWindow;




SynthDef('white', {
	var sig, env, envgen;
	sig = WhiteNoise.ar(0.03);
	env = Env.asr(0.5, 1, 1);
	envgen = EnvGen.kr(env, gate: \gate.kr(1), doneAction: 2);
	sig = sig * envgen;
	sig = sig * 0.2;
	Out.ar(0, sig ! 2);
}).add;


(

SynthDef('zap', {
	var sig, env, envgen;
	sig = Pulse.ar(freq: \freq.ar(89), width: 0.5);
	// env = Env(levels: [0, 1, 0], times: [0, 1], curve: 1);
	env = Env.linen(\atk.kr(0), \sustain.kr(1), \rel.kr(0), 1, curve: \squared);
	envgen = EnvGen.kr(env, doneAction: 2);
	sig = sig * \amp.kr(0.5);
	Out.ar(0, sig ! 2);
}).add;


~split = Pbind(
	\instrument, \zap,
	\freq, Pseq([89], inf),
	\dur, Prand([0.5, Pseq([0.13, 0.13, 0.13], 1), Pseq([0.15, 0.7], 1), Rest(1), Rest(0.5)], inf),
	\amp, Prand([0.1, 0.2, 0.3], inf);
	// \sustain, Prand([0.5, [0.1, 0.1, 0.1], [0.2, 0.3], [Rest(0.125), 0.375], Rest(1)], inf);
	// \sustain, Prand([0.1, 0.1, 0.1], inf);
);

)



(

SynthDef('sine', {
	var sig, env, envgen;
	sig = SinOsc.ar(freq: \freq.ar(440));
	env = Env.linen(0.005, \dec.kr(0.16), 0.05, 0.6);
	envgen = EnvGen.kr(env, doneAction: 1);
	sig = sig * envgen;
	sig = sig * \amp.kr(0.5);
	Out.ar(0, sig ! 2);
}).add;

~start = Pbind(
	\instrument, \sine,
	\freq, Pseq([330, 494, 392, 622], 1),
	\dur, 0.17
);


)






(

SynthDef('bell', {
	var sig;
	sig = PlayBuf.ar(2, ~bell.bufnum, rate: \rate.kr(1));
	sig = sig * 0.2;
	Out.ar(0, sig);
}).add;


~first = Pseq([0.5, 0.75, 0.6, 0.75, 0.95, 0.75, 0.6, 0.75], 1);
~second = Pseq([0.47, 0.75, 0.67, 0.75, 0.8, 0.75, 0.67, 0.75], 1);


~ring = Pbind(
	\instrument, \bell,

	\rate, Pseq([~first, ~second], inf),
	\dur, 0.6
);


SynthDef('vocal', {
	var sig, env, envgen;
	sig = PlayBuf.ar(2, \buf.kr(~vocal.bufnum, rate: \rate.kr(1.7));
	env = Env.linen(0.1, 0.5, 0.1, 1);
	envgen = EnvGen.kr(env, doneAction: 2);
	sig = sig * envgen;
	sig = sig.clip;
	sig = sig * 0.2;
	Out.ar(0, sig);
}).add;


~secondVocal = Pbind(
	\instrument, \vocal,
	\rate, Pseq([1.7, 1.75, 1.8, 1.85, 1.8, 1.75, 1.7], 1),
	\dur, 0.06
);

)

(

SynthDef('footStep', {
	var sig, env, envgen;
	sig = PlayBuf.ar(2, ~footStep.bufnum, rate: \rate.kr(0.8), loop: 1);
	env = Env.linen(0.5, 10, 3);
	envgen = EnvGen.kr(env, doneAction: 2);
	sig = sig * envgen;
	sig = sig * 0.3;
	Out.ar(0, sig);
}).add;


)



(

SynthDef(\dela, {
	var sig, res;
	sig = In.ar(\in.ir(7), 2);
	res = CombL.ar(sig, 1, \deltime.kr(0.2)) * 1.5;
	sig = sig.blend(res, \wet.kr(1));
	sig = sig * 0.1;
	Out.ar(\out.ir(0), sig);
}).add;


SynthDef(\rever, {
	var sig, res;
	sig = In.ar(\in.ir(3), 2);
	res = FreeVerb.ar(sig, 0.99, 0.99, 0.5);
	sig = sig.blend(res, \wet.kr(0.5));
	Out.ar(\out.ir(0), sig);
}).add;

~revbus = Bus.audio(s, 2);
~delbus = Bus.audio(s, 2);

SynthDef(\clap, {
	var sig;
	sig = PlayBuf.ar(2, ~clap.bufnum, \rate.kr(1));
	sig = sig * \amp.kr(0.15);
	Out.ar(\out.ir(0), sig);
}).add;


~appro = Pbind(
	\instrument, \clap,
	\dur, Pseq([Pseq([0.25], 4), Pseq([0.1], 10)], 1),
	\amp, Pseq([Pseq([0.25], 4), Pseq([0.3], 10)], 1)
);


)



(

SynthDef(\heartBeat, {
	var sig, dec, env, envgen, phase;
	phase = Phasor.ar(0, \rate.kr(1), \samp.kr(1000), BufFrames.kr(~heartBeat.bufnum));
	sig = BufRd.ar(2, ~heartBeat.bufnum, phase);
/*	sig = PlayBuf.ar(2, ~heartBeat.bufnum, rate: \rate.kr(1), loop: 1, doneAction: 3);*/
	env = Env.linen(0.3, 1, \dec.kr(60));
	envgen = EnvGen.kr(env, doneAction: 3);
	sig = sig * envgen;
	sig = sig * 0.3;
	Out.ar(0, sig);
}).add;


)



(

SynthDef('saw', {
	var sig, env, envgen;
	sig = Saw.ar(\freq.ar(440));
	// env = Env.adsr(\atk.kr(0.05), \dec.kr(0.3), \sus.kr(0.5), \rel.kr(1));
	env = Env.linen(\atk.kr(0.01), \sus.kr(0.05), \rel.kr(0.05));
	envgen = EnvGen.ar(env, gate: 1, doneAction: 2);
	sig = sig * envgen;
	// sig = LPF.ar(sig, \cutoff.kr(500));
	sig = sig.distort;
	sig = sig * \amp.kr(0.2);
	Out.ar(0, sig ! 2);
}).add;


SynthDef('day1', {
	var sig, fmfreq, env,envgen;
	fmfreq = SinOsc.kr(\freq.kr(3)).exprange(\low.kr(60), \high.kr(1500));
	sig = Saw.ar(fmfreq);
	sig = sig * \amp.kr(0.4);
	env = Env.linen(0.03, 1, 0.5, 0.5);
	envgen = EnvGen.kr(env, 1, doneAction: 1);
	sig = sig * envgen;
	sig = sig * 0.1;
	Out.ar(0,sig ! 2);
}).add;

~day1saw = Pbind(
	\instrument, \day1,
	\low, Prand([100, 200, 150, 180, 300], inf),
	\high, Prand([700, 800, 600, 500, 900, 1000, 1300, 1500, 400, 300], inf),
	\freq, Prand([5, 6, 7, 8, 3, 4, 1, 0.5, 0.75], inf),
	\amp, 1,
	\dur, 0.7
);



~day2saw = Pbind(
	\instrument, \saw,
	\freq, Pseq([[440, 220, 1000], [220, 110, 330], [550, 660, 770], [800, 600, 850]], inf),
	\dur, Pdefn(\du, 0.25),
	\dec, Pdefn(\de, 0.5),
	\amp, Pseries(0.05, 0.01, 24);
);



)




(

SynthDef('bass', { |freq = 110|
	var sig, env, envgen;
	sig = SinOsc.ar(freq) * 2 + SinOsc.ar(freq * 2) * 0.3 + SinOsc.ar(freq * 3) * 0.1 + SinOsc.ar(freq * 4) * 0.02;
	env = Env.linen(\atk.kr(0), \sustain.kr(0.5), \rel.kr(0.05), 1, curve: \squared);
	envgen = EnvGen.kr(env, doneAction: 2);
	sig = sig * envgen;
	Out.ar(0, sig ! 2);
}).add;

~bass = Pbind(
	\instrument, \bass,
	\freq, Prand([33, 44, 58, 78, 104, 87, 62, 65, 46], inf),
	\dur, 0.15
);


)



(

SynthDef('string', {
	var sig, phase, b = ~scaryString.bufnum, env;
	phase = Phasor.ar(0, BufRateScale.kr(b), BufFrames.kr(b) / 2.4, BufFrames.kr(b) / 2, BufFrames.kr(b) / 2);
	sig = BufRd.ar(2, b, phase, inf);
	sig = sig * 0.1;
	env = Env.new([0, 1], [2], \lin);
	sig = sig * EnvGen.kr(env);
	Out.ar(0, sig);
}).add;

x = Synth(\string);

)



(

SynthDef('reverse', {
	var sig, phs, buf = ~reverse.bufnum, env, envgen;
	phs = SinOsc.ar(0.03).range(0, BufFrames.kr(buf));
	sig = BufRd.ar(2, bufnum: buf, phase: phs);
	Done.kr(sig);
	sig = sig * 0.7;
	Out.ar(0, sig ! 2);
}).add; //transition


)



(

SynthDef('sawdown', { |freq|
	var sig, env, envgen, sig2;
	sig2 = SinOsc.kr(\round.kr(1), pi/2).range(freq, freq - 40);
	sig = Saw.ar(sig2);
	env = Env.linen(\atk.kr(0.05), \sus.kr(3), \rel.kr(0.5));
	// env = Env.adsr(\atk.kr(0.05), \dec.kr(0.3), \sus.kr(0.5), \rel.kr(1));
	envgen = EnvGen.ar(env, gate: \gate.ar(1), doneAction: 2);
	sig = sig * envgen;
	sig = sig * \amp.kr(0.1);
	Out.ar(0, sig ! 2);
}).add;

o = {
	var n = 440, v = 0.7, i = 0;
	while({i <= 6}, {
		Synth('sawdown', [freq: n, atk: v, rel: v]);
		0.2.wait;
		n = n + 150;
		v = v + 0.4;
		i = i + 1;
	});

} //second last or last day


)



(

~lastDay = Pbind(
	\instrument, \sine,
	\freq, Prand([262, 294, 330, 370, 415, 466, 523, 587, 659, 740, 831, 932, 988], inf),
	\dur, Pseries(1, Pseq([Pseq([-0.03], 30), Pseq([0], inf)], 1), inf),
	\amp, 0.07,
	\dec, Pseries(0.16, Pseq([Pseq([-0.0027], 30), Pseq([0], inf)], 1), inf)

);

~lastDayLow = Pbind(
	\instrument, \sine,
	\freq, Prand([104, 117, 131, 147, 165, 185, 208, 233], inf),
	\dur, 0.1, // modify to change
	\amp, Pseries(0.01, Pseq([Pseq([0.006], 25), Pseq([0], inf)], 1), inf),
	\dec, 0.079

);

~lastDayHigh = Pbind(
	\instrument, \saw,
	\freq, Prand([523, 587, 659, 740, 831, 932], inf),
	\dur, 0.1,
	\amp, 0.01,
	\dec, Pseries(0.16, Pseq([Pseq([-0.0027], 30), Pseq([0], inf)], 1), inf)

);


~last = Pbind(
	\instrument, \saw,
	\freq, Pseq([659, 466, 699] * 1.5, inf),
	\dur, Pdefn(\du, 0.05),
	\dec, Pdefn(\de, 0.5)
);



)






~whiteNoise = Synth(\white);
~whiteNoise.set(\gate, 0);


~splitPlay = ~split.play;
~splitPlay.stop;

~start.play;

~ringPlay = ~ring.play;
~ringPlay.stop;


~firstVocal = Synth(\vocal);

~secondVocal.play;

~step = Synth(\footStep);

~step.free;

Synth(\clap);



~appro.play;

~appro.stop;



~heartPlay = Synth(\heartBeat, [rate: 1]);

~heartPlay.free;

Synth(\heartBeat, [rate: 1.7, dec: 10]);


~fast = Synth(\footStep, [rate: 0.8]);


~day1 = ~day1saw.play;

~day1.stop;

~da2 = ~day2saw.play;

~da2.stop;


~bassPlay = ~bass.play;

~bassPlay.stop;



a = Synth('reverse');

a.free;

~interlude2 = Routine.new(o);
~interlude2.play;


a = ~lastDay.play;
b = ~lastDayLow.play;
c = ~lastDayHigh.play;

a.stop;
b.stop;
c.stop;


m = ~last.play;
m.stop;



