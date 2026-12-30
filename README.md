# TL494 Buck Converter: 12 V to 5 V, with an Adjustable 0 V to 5 V Version | LTspice

![TL494 buck converter schematic](docs/tl494_buck_schematic.png)

## Overview

This project is a 12 V to 5 V, 1 A buck converter that I designed in LTspice so that it can be built on a solderless breadboard. It is controlled by a TL494 PWM controller and uses only through-hole parts. Because a breadboard prototype is easy to miswire, the design includes several layers of protection, and each of them was checked in simulation against the specific fault it is meant to handle.

The repository also contains an adjustable version whose output can be set from 0 V to 5 V with a potentiometer. Its first simulations showed a start-up peak of 1.3 V even at the 0 V setting, which I traced to the error amplifier of the TL494 and removed with a small start-up hold circuit. The repository also includes an earlier version of the same converter in which the controller is built from discrete op-amps, an averaged model that I used to design the control loop, and the series of small circuits that led up to the final design.

## Design

The converter uses a P-channel MOSFET (IRF9Z24N) as the high-side switch and a 1N5822 Schottky diode as the freewheeling path. The main filter is a 100 µH inductor with a 100 µF capacitor, and a second 3.3 µH and 180 µF stage removes most of the remaining switching ripple. The feedback is taken before the second stage so that its resonance stays outside the control loop.

The TL494 runs at 97 kHz, which is set by Rt and Ct through f = 1.1/(Rt·Ct). Its first error amplifier compares the divided output voltage with a soft-started reference and is compensated with a PI network and an additional phase-boost branch. A trimmer in the reference divider allows the output to be set between about 4.7 V and 5.3 V, which is enough to cancel the ±5 % tolerance of the TL494 reference.

| Parameter | Value |
|---|---|
| Input voltage | 12 V nominal, about 7 V to 18 V usable |
| Output voltage | 5.00 V, adjustable with a trimmer |
| Output current | 1 A nominal, 2 A maximum |
| Switching frequency | 97 kHz |
| Control method | Voltage mode with PI and phase-boost compensation and soft-start |

The TL494 cannot drive the gate of a high-side P-channel MOSFET directly. Its two output transistors are connected in parallel and pull a node that is held high by a 1 kΩ resistor to ground. This signal drives a complementary emitter follower made of a 2N3904 and a 2N3906, which charges and discharges the gate through 10 Ω. When the TL494 output is on, the gate is pulled low and the MOSFET conducts. Because the driver runs from the input supply, the source-to-gate voltage cannot exceed the input voltage, which stays within the ±20 V rating of the IRF9Z24N.

| Function | Parts |
|---|---|
| Controller | TL494CN, Rt 11 kΩ, Ct 1 nF |
| Power switch | IRF9Z24N P-channel MOSFET |
| Freewheeling diode | 1N5822 Schottky, 40 V, 3 A |
| Output filter | 100 µH and 100 µF, followed by 3.3 µH and 180 µF |
| Input capacitor | 470 µF |
| Gate driver | 2N3904 and 2N3906 emitter follower, 10 Ω gate resistor |
| Compensation | 82 kΩ and 6.8 nF PI network, 39 pF high-frequency pole, 2.2 kΩ and 6.8 nF phase-boost branch |
| Current sensing | 0.05 Ω sense resistor and 0.2 Ω MOSFET source resistor |
| Crowbar | TL431, 2N3906, BT151 thyristor |
| Reverse-polarity protection | Second IRF9Z24N in series with the input |
| Input fuse | 2 A fast-acting, 5 x 20 mm (1 A for the first power-up) |

## Protection

The protection circuits were added one at a time, whenever a fault simulation showed that the design could be damaged.

An output overvoltage, for example after the MOSFET fails short, is handled by a crowbar. A TL431 detects when the output exceeds 5.66 V and fires a BT151 thyristor through a 2N3906, which clamps the output to about 1 V and blows the input fuse. The 2N3906 lets the TL431 measure against the true ground, so the threshold does not shift with the thyristor gate voltage.

Overloads and output short circuits are handled by the second error amplifier of the TL494, which measures the inductor current across a 0.05 Ω resistor and reduces the duty cycle above about 2.1 A. This resistor connects the system ground to a separate power ground, which carries the input return, the diode and the thyristor. As a result, a short from the output to any point of the system ground still passes through the sense resistor and is limited.

A second, faster current limit protects the MOSFET itself. A 0.2 Ω resistor in its source turns on a PNP transistor above about 3 A, and this transistor pulls up the dead-time input of the TL494 to end the switching cycle immediately.

A reversed input is blocked by a second IRF9Z24N placed in series with the supply. When the polarity is correct its gate sits at ground and it conducts with a drop of only about 0.08 V, while a reversed supply leaves it switched off.

Finally, a 470 Ω bleeder resistor draws about 10 mA at all times. Without it, the output could hang above 5 V for seconds after the load was removed, because a buck converter can deliver current to its output but cannot pull current from it.

| Fault | Simulated result |
|---|---|
| MOSFET fails short | The output peaks at 5.76 V and the fuse opens 14 ms later. |
| Output shorted to ground | The inductor current briefly rises to about 4.5 A and settles at 2.12 A within half a millisecond. The input then draws only 0.15 A and the fuse does not blow. |
| Input polarity reversed | Less than 0.05 V and about 6 µA reach the circuit. |
| 2 A load suddenly removed | The output peaks at 5.35 V, so the crowbar is not triggered. |

### Output short circuit

The output is shorted to ground at 30 ms. The output voltage collapses, and after a short peak the inductor current is held at about 2.1 A by the current-limit amplifier.

![Output short circuit](docs/tl494_short_circuit.png)

### MOSFET failure

The MOSFET is shorted from drain to source at 30 ms. The output rises to 5.76 V before the crowbar fires and clamps it to about 1 V. The fuse then carries about 20 A until it opens at 44 ms, after which the output falls to zero.

![MOSFET short circuit](docs/tl494_mosfet_short.png)

## Results

| Test | Result |
|---|---|
| Output at 1 A | 4.998 V with 1.1 mVpp ripple |
| Start-up | The output rises without overshoot and reaches 4.9 V in 5.9 ms. |
| Load step from 1 A to 1.5 A and back | The output stays between 4.915 V and 5.072 V. |
| Output at 2 A | 4.98 V |
| No load | 5.016 V |
| Efficiency at 12 V and 1 A | About 90 %, measured before the reverse-polarity and fast current-limit circuits were added and without the quiescent current of the TL494 |

### Start-up

The soft-start brings the output up smoothly, and it reaches its final value without any overshoot.

![Start-up](docs/tl494_startup.png)

### Output ripple

At 1 A the remaining ripple is about 1 mVpp at the 97 kHz switching frequency. It looks sinusoidal because the two LC stages remove the higher harmonics of the triangular inductor current. The short spikes appear at the switching edges, and on a real board they will be considerably larger because of parasitic inductance.

![Output ripple](docs/tl494_ripple.png)

### Load step

The load rises from 1 A to 1.5 A at 30 ms and returns to 1 A at 35 ms. The output dips to 4.915 V after the first step and overshoots to 5.072 V after the second one, and it settles within a fraction of a millisecond in both cases.

![Load step](docs/tl494_load_step.png)

The error-amplifier slew rate of the TL494 is not given in its datasheet, so I repeated the load-step test with a slew rate five times lower than the one in the model. The response did not change, which shows that the design does not depend on this unknown value.

### Discrete controller version

The earlier version in `Draft9.asc` builds the oscillator, the Type-III compensator and the PWM comparator from op-amps. It produces 5.017 V with 2.3 mVpp ripple, starts up in 4.8 ms and reaches about 92 % efficiency. Its only overvoltage protection is a TVS diode, which limits a shorted-MOSFET fault to about 8.7 V until the fuse opens. That result is the reason the TL494 version uses a crowbar instead.

![Start-up of the discrete version](docs/draft9_startup.png)

The output of the discrete version starts rising after about 0.3 ms and approaches 5 V in roughly 5 ms. The small steps during the first millisecond show that its start-up is less smooth than that of the TL494 version.

### Loop gain

The loop of the discrete version was designed with the averaged model in `Draft10_bode.asc`. In this model the switch, the diode and the PWM comparator are replaced by their average behaviour, so that an AC analysis can be run on the converter. A small AC source between the output and the feedback divider breaks the loop, and the ratio of the voltages on its two sides gives the loop gain.

![Averaged model for the loop-gain analysis](docs/draft10_bode_schematic.png)

The loop gain crosses 0 dB at 8.9 kHz, where its phase is about −109°, which gives a phase margin of 71°. The peak near 1.6 kHz is the resonance of the 100 µH and 100 µF output filter, and the phase boost of the Type-III compensator keeps the phase well above −180° around the crossover.

![Loop gain of the discrete version](docs/draft10_loop_gain.png)

## Adjustable 0 V to 5 V version

`TL494_buck_adjustable.asc` turns the converter into a small adjustable supply. Only the reference divider changes. A 10 kΩ potentiometer is connected between the 5 V reference and ground, and the top of the soft-start resistor Rss is moved from the reference to its wiper. The 41.2 kΩ resistor and the trimmer are replaced by 47 kΩ and 5.1 kΩ in series, which keeps the total resistance of the divider and therefore the impedance seen by the compensation network unchanged. The power stage, the compensation and all protection circuits are the same as in the main design, and a small start-up hold circuit is added, which is described below.

![Adjustable TL494 buck converter schematic](docs/tl494_adjustable_schematic.png)

The output follows the wiper voltage almost one to one, so it can be set anywhere between 0 V and the reference voltage. In the schematic the wiper position is set with `.param pos`, from 0 for 0 V to 1 for the full reference, and a 20 Ω end resistance models a real potentiometer.

| Potentiometer position | Output with a 5 Ω load | Ripple | Efficiency |
|---|---|---|---|
| 0 | 0.007 V | 3 mVpp | |
| 0.1 | 0.506 V | 1.2 mVpp | 42 % |
| 0.2 | 1.001 V | 1.2 mVpp | 64 % |
| 0.4 | 1.983 V | 1.1 mVpp | 79 % |
| 0.66 | 3.265 V | 1.0 mVpp | 85 % |
| 1 | 4.992 V | 1.2 mVpp | 87 % |

The efficiency falls at low output voltages because the fixed losses of the controller, the gate driver, the bleeder resistor and the diode become large compared with the output power. At 0.5 V, for example, the forward voltage of the diode is more than half of the output voltage.

With the 10 Ω load resistor that is planned for the first breadboard tests, the results are similar.

| Setting | Output with a 10 Ω load | Ripple | Input current at 12 V | Efficiency |
|---|---|---|---|---|
| Full | 5.001 V | 1.1 mVpp | 0.24 A | 88 % |
| Half | 2.479 V | 1.2 mVpp | 0.06 A | 80 % |

The hardest case for the power stage is a low setting with a heavy load, because the diode then conducts for most of the switching period. With the potentiometer at 0.1 and a 0.25 Ω load the output is 0.474 V at 1.89 A, and the parts stay within their ratings.

| Quantity | Full setting, 10 Ω | Setting 0.1, 0.25 Ω | Rating |
|---|---|---|---|
| Output current | 0.50 A | 1.89 A | 2 A design maximum |
| Inductor peak current | 0.67 A | 1.95 A | |
| MOSFET RMS current | 0.35 A | 0.60 A | 12 A continuous (IRF9Z24N) |
| MOSFET peak current at the switching edges | 2.1 A | 3.6 A | 48 A pulsed |
| MOSFET drain-to-source voltage | 12.3 V | 12.4 V | 55 V |
| MOSFET source-to-gate voltage | 11.3 V | 10.8 V | 20 V |
| Average diode current | 0.28 A | 1.70 A | 3 A (1N5822) |

| Test | Result |
|---|---|
| Load step from 0.65 A to 0.98 A and back at 3.27 V | The output stays between 3.212 V and 3.313 V. |
| Output shorted to ground at 2.5 V | The inductor current peaks at 4.4 A and settles at 2.12 A. The input draws 0.15 A. |
| No load at full setting | 5.01 V |
| No load at 1 V | 1.004 V, with a start-up peak of 1.025 V |
| Supply rising slowly over 20 ms, setting 0 V | The output stays below 0.1 mV. |

### Start-up hold

Without extra parts this version had one problem. When power was applied at a low setting, the output jumped to about 1.3 V for a few milliseconds, even with the potentiometer at 0 V. The cause is the error-amplifier output, which starts at its lower limit when the TL494 reference becomes valid. At a low setting it then has to rise by more than 3 V, and because the compensation capacitor Cf connects it to the reference input, this movement pushes the reference up for a moment and the output follows. At the 5 V setting the same effect is hidden in the normal start-up.

An offset on the error amplifier, three variants of the dead-time soft-start recommended in the TL494 datasheet and a pre-charge of the error-amplifier output did not remove the peak. What worked was to hold the other input, the divided output voltage on 1IN+, high for the first few milliseconds. When the reference appears, Ch pulls 1IN+ up through Qh1, which is used as a diode, so the error amplifier sees an output that is too high and keeps the switch off by itself. The disturbance of the reference node fades away during this hold. Ch then charges through Rh with a time constant of about 5 ms, Qh1 turns off, and the error amplifier takes over from its correct operating point. Qh2 resets Ch when the power is removed, so the hold also works after a quick restart. In normal operation Qh1 is reverse biased, and the load-step result is the same as without the hold circuit.

| Setting | Start-up peak without the hold | With the hold |
|---|---|---|
| 0 V | 1.30 V | 0.1 mV |
| 2.5 V | no overshoot | no overshoot |
| 5 V | no overshoot | no overshoot |

The price is a slightly slower start-up. At the full setting the output reaches 90 % of its final value after about 5 ms instead of 3.3 ms.

The remaining difference from the main design is that there is no separate trimmer, so the highest output voltage equals the TL494 reference and carries its ±5 % tolerance.

## Breadboard version with the parts I have

When I ordered the parts, some of them were not available or came with different values, so I made a second copy of both schematics with the parts that are actually on my desk. `TL494_buck_breadboard.asc` is the fixed 5 V version and `TL494_buck_adjustable_breadboard.asc` is the adjustable one. The circuit is the same, only these values changed.

| Part | Main design | Breadboard version | Reason |
|---|---|---|---|
| Qp, Qc, Qcl | 2N3906 | BD140 | I had no 2N3906. The BD140 model in `tl494_buck_models.lib` is approximate |
| Qn, Qh1, Qh2 | 2N3904 | 2N2222 | |
| Cp | 39 pF | 33 pF | nearest value I had |
| Rcs1 | 47 kΩ | 100 kΩ | current limit lowered from 2.1 A to 1.0 A, because breadboard contacts are rated for about 1 A |
| L1, L2 series resistance | 68 mΩ, 18 mΩ | 250 mΩ, 50 mΩ | radial inductors I bought |
| Cout, C2 | 100 µF, 180 µF with low ESR | 100 µF, 2 x 100 µF general purpose | ESR of 0.4 Ω per capacitor |
| Adapter | 12 V | 12.6 V | measured no-load voltage of my adapter |
| Load | 5 Ω | 10 Ω power resistor | 0.5 A for the first tests |
| BT151 cathode and Rgk | PGND | GND | see below |

With the lower current limit the crowbar also became gentler. The BT151 cathode now returns to GND, so the thyristor current flows through the sense resistor and the current limit holds it at 1 A. If the feedback wire falls out, about 1.4 W is dissipated instead of 11 W.

The fixed version gives 4.99 V at 0.52 A with 10 mVpp of ripple, and the oscillator runs at 96.7 kHz. The adjustable version with the pot at the top gives 4.985 V and the same ripple. The ripple is about ten times higher than in the main design because of the ESR of the general purpose capacitors, which is still small for a 5 V supply. The note on the schematic also lists 86 % efficiency and 0.24 A input current at 0.5 A, and 0.07 A input current with the output shorted.

![Adjustable breadboard schematic](docs/tl494_breadboard_schematic.png)

The order in which I am building it, with a test after every step, is in [BUILD_GUIDE.md](BUILD_GUIDE.md).

## Files

| File | Description |
|---|---|
| `TL494_buck.asc` | The breadboard design with comments in Turkish |
| `TL494_buck_EN.asc` | The same design with comments in English |
| `TL494_buck_adjustable.asc` | The adjustable 0 V to 5 V version |
| `TL494_buck_breadboard.asc` | The fixed 5 V version with the parts I have |
| `TL494_buck_adjustable_breadboard.asc` | The adjustable version with the parts I have |
| `BUILD_GUIDE.md` | Step by step build order for the breadboard |
| `TL494_buck_tb_load_step.asc` | Test bench for a 1 A to 1.5 A load step |
| `TL494_buck_tb_short_circuit.asc` | Test bench for an output short to ground |
| `TL494_buck_tb_mosfet_short.asc` | Test bench for a MOSFET that fails short |
| `Draft9.asc` | The discrete controller version |
| `Draft10_bode.asc` | The averaged model used for the loop-gain analysis |
| `tl494_buck_models.lib` | Models for the 1N5822, TL431, BT151, BD140 and the fuse |
| `subcircuits/TL494.sub` | The TL494 model |
| `TL431.asy`, `TL494.asy`, `FUSE.asy` | Symbols used by the schematics |
| `learning-path/` | The small circuits that led up to this design |

All paths are relative, so the folder structure has to be kept for the schematics to run.

## Models

The TL494 model is based on the one that ships with LTspice. I made four corrections to it. The oscillator now follows f = 1.1/(Rt·Ct) as stated in the TI datasheet, the error amplifiers have the datasheet bandwidth of 800 kHz with an estimated slew rate of 0.5 V/µs, and the reference is exactly 5.00 V. The original slew rate was so low that it made the loop oscillate in simulation. The fourth correction concerns start-up. In the original model the reference followed the supply from about 1.5 V and the output transistors could switch at almost any supply voltage. According to Figure 8-8 and section 7.3.1 of the TI datasheet, the reference stays at 0 V below a supply of 4 V and the output logic is powered from it, so the model now keeps the outputs off until the reference is valid. This change does not affect the results of the main design, which still reaches 4.9 V in 5.9 ms without overshoot.

The 1N5822 model was published by Vishay and was created by A. Bürmen (Thomatronik GmbH). The TL431, BT151, fuse and PTC models are approximate behavioural models that I wrote from datasheet values. Their thresholds can be trusted, while their timing should be treated as approximate. Both MOSFETs use the IRF9Z24S_L model from the LTspice library, which has the same die as the IRF9Z24N.

## Learning path

The design grew step by step from basic circuits, and these intermediate files are kept in `learning-path/`.

| Step | Circuit | Schematic |
|---|---|---|
| 1 | A voltage divider, which was my first LTspice simulation | [view](docs/learning-path/01_voltage_divider.png) |
| 2 | A transistor relaxation oscillator that produces a sawtooth | [view](docs/learning-path/02_bjt_sawtooth_generator.png) |
| 3 | An inverting op-amp amplifier driven by a square wave | [view](docs/learning-path/03_opamp_inverting_amplifier.png) |
| 4 | An op-amp integrator that turns the square wave into a triangle, which later became the PWM ramp | [view](docs/learning-path/04_opamp_integrator.png) |
| 5 | The integrator driving a first-order RC plant in open loop | [view](docs/learning-path/05_integrator_with_rc_plant.png) |
| 6 | An op-amp PI controller that closes the loop around the RC plant | [view](docs/learning-path/06_pi_control_loop_rc_plant.png) |
| 7 | The step response of the PI loop | [view](docs/learning-path/07_pi_control_loop_step_response.png) |
| 8 | An open-loop buck converter with an ideal switch | [view](docs/learning-path/08_open_loop_buck_ideal_switch.png) |
| 9 | The averaged model and loop-gain design in `Draft10_bode.asc` | [view](docs/draft10_bode_schematic.png) |
| 10 | The closed-loop buck with a discrete controller in `Draft9.asc` | [view](docs/discrete_buck_draft9.png) |
| 11 | The breadboard design with full protection in `TL494_buck.asc` | [view](docs/tl494_buck_schematic.png) |

## Breadboard notes

For the first power-up the load should stay at or below 0.5 A and a 1 A fuse should be used, because breadboard contacts are only rated for about 1 A. The power loop formed by the input capacitor, the MOSFET, the diode and the inductor should be kept as short as possible. The load resistor, the fuse holder and the DC jack stay off the breadboard, since the load resistor gets hot and the other two do not fit. The power ground and the system ground go on separate rails that are joined only through the sense resistor. The simulation contains no parasitic inductance, so the switching spikes and the ripple on a real board will be noticeably larger.

## Status

The design and all fault simulations are complete, and the breadboard prototype of the main design is being assembled. The input stage with the fuse and the reverse-polarity MOSFET is built and works, with a drop of 0.01 V across the MOSFET at no load. The TL494 is wired with its timing and decoupling parts, and its reference measures 4.99 V. The gate driver, the power stage and the crowbar are next. After the prototype has been measured, the design will be moved to a PCB in KiCad with surface-mount parts and a shielded inductor.

## Tools

LTspice 26.0.1

## License

The schematics, test benches, documentation and my own behavioural models are released under the Apache License 2.0, which is given in `LICENSE`. The 1N5822 model remains under the terms of Vishay, and the TL494 model and the IRF9Z24S_L model belong to the LTspice library of Analog Devices, so they are included only to keep the schematics runnable.
