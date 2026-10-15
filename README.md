# TL494 Buck Converter, 12 V to 5 V | LTspice

![TL494 buck converter schematic](docs/tl494_buck_schematic.png)

## Overview

This project is a 12 V to 5 V, 1 A buck converter that I designed in LTspice so that it can be built on a solderless breadboard. It is controlled by a TL494 PWM controller and uses only through-hole parts. Because a breadboard prototype is easy to miswire, the design includes several layers of protection, and each of them was checked in simulation against the specific fault it is meant to handle.

The repository also contains an earlier version of the same converter in which the controller is built from discrete op-amps, an averaged model that I used to design the control loop, and the series of small circuits that led up to the final design.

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

## Files

| File | Description |
|---|---|
| `TL494_buck.asc` | The breadboard design with comments in Turkish |
| `TL494_buck_EN.asc` | The same design with comments in English |
| `TL494_buck_tb_load_step.asc` | Test bench for a 1 A to 1.5 A load step |
| `TL494_buck_tb_short_circuit.asc` | Test bench for an output short to ground |
| `TL494_buck_tb_mosfet_short.asc` | Test bench for a MOSFET that fails short |
| `Draft9.asc` | The discrete controller version |
| `Draft10_bode.asc` | The averaged model used for the loop-gain analysis |
| `tl494_buck_models.lib` | Models for the 1N5822, TL431, BT151 and the fuse |
| `subcircuits/TL494.sub` | The TL494 model |
| `TL431.asy`, `TL494.asy`, `FUSE.asy` | Symbols used by the schematics |
| `learning-path/` | The small circuits that led up to this design |

All paths are relative, so the folder structure has to be kept for the schematics to run.

## Models

The TL494 model is based on the one that ships with LTspice. I made three corrections to it. The oscillator now follows f = 1.1/(Rt·Ct) as stated in the TI datasheet, the error amplifiers have the datasheet bandwidth of 800 kHz with an estimated slew rate of 0.5 V/µs, and the reference is exactly 5.00 V. The original slew rate was so low that it made the loop oscillate in simulation.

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

The design and all fault simulations are complete. The next steps are to build the breadboard prototype and measure it, and then to move the design to a PCB in KiCad with surface-mount parts and a shielded inductor.

## Tools

LTspice 26.0.1

## License

The schematics, test benches, documentation and my own behavioural models are released under the Apache License 2.0, which is given in `LICENSE`. The 1N5822 model remains under the terms of Vishay, and the TL494 model and the IRF9Z24S_L model belong to the LTspice library of Analog Devices, so they are included only to keep the schematics runnable.
