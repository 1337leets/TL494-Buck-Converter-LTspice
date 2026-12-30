# Breadboard build guide

This is the order I am following to build `TL494_buck_adjustable_breadboard.asc`, the adjustable 0 V to 5 V version with the parts I have. The fixed 5 V version `TL494_buck_breadboard.asc` differs only in the parts of step 7, everything else is the same.

A few rules hold for every step.

- Power paths use solid wire and signals use jumper wires.
- PGND and GND meet only at Rsense.
- The adapter goes into the wall socket last.
- After each step, unplug it before adding the next part.

## 0. Done so far

- [x] DC jack, 1 A fuse, M2 (IRF9Z24N) drain. M2 gate through 10k to PGND
- [x] Cin 470 µF between the M2 source (vin) and PGND, with vin and PGND on the top rails
- [x] Rsense, 2 x 0.1 Ω in parallel between the PGND rail and the GND rail (the only joining point)
- [x] TL494 VCC (12) to vin, GND (7) to GND. Measured REF 4.99 V, CT 1.5 V, RT 3.5 V
- [x] Ct 1 nF (5-7), Rt 10k + 1k (6-GND), Cvcc 100 nF (12-7), Cref 100 nF (14-GND)
- [x] Ccsn 1 nF (15-GND), Cfcs 1 nF (16-GND), Cp 33 pF (2-3)
- [ ] Rf 82.7k (68k + 10k + 4.7k) in series with Cf 6.8 nF, between pin 3 and pin 2
- [ ] Rr2 100k (pin 2 to GND), Rr3 5.1k (up from pin 2), Rr1 47k (up from the top of Rr3), Css 22 nF (top of Rr1 to GND), Rss 47k (top of Rr1 to the pot wiper, not to REF). The pot is 10k (or 22k) with its ends on REF and GND. The start-up hold is in step 7
- [ ] Rx 2.2k in series with Cx 6.8 nF, between pin 2 and GND

## 1. TL494 pins

All 16 pins are connected, none is left open.

| Pin | Name | Connections |
|---|---|---|
| 1 | 1IN+ | Rt1 100k to out1 (where L1 meets Cout), Rb1 100k to GND, emitter of Qh1 |
| 2 | 1IN− | Rr2 100k to GND, the Rr3/Rr1/Rss divider (pot), Rf + Cf, Cp, Rx + Cx |
| 3 | FB | Cp 33 pF to pin 2, Rf + Cf to pin 2, Ccc 10 nF + Rcc 10k in series to pin 15 |
| 4 | DTC | Rdt1 47k to REF, Rdt2 5.1k to GND, Cdtc 1 nF to GND, Rccl 1k to Qcl |
| 5 | CT | Ct 1 nF to GND |
| 6 | RT | Rt 11k to GND |
| 7 | GND | GND |
| 8 | C1 | the drv node (joined with pin 11), Rpu 1k to vin |
| 9 | E1 | GND |
| 10 | E2 | GND |
| 11 | C2 | same node as pin 8 (drv) |
| 12 | VCC | vin, Cvcc 100 nF to pin 7 |
| 13 | OC | GND (both outputs work in parallel) |
| 14 | REF | Cref 100 nF to GND, the REF rail |
| 15 | 2IN− | Rcs1 100k to REF, Rcs2 1k to the PGND leg of Rsense (Kelvin), Ccsn 1 nF |
| 16 | 2IN+ | Rfcs 1k to the GND leg of Rsense (Kelvin), Cfcs 1 nF to GND |

## 2. Step A, finish the TL494 (no power stage yet)

- Pin 4 gets Rdt1 47k to REF, Rdt2 5.1k to GND and Cdtc 1 nF to GND.
- Join pins 8 and 11, this is drv. Put Rpu 1k between drv and vin. Pins 9, 10 and 13 go to GND.
- Pin 1 gets Rb1 100k to GND. Leave Rt1 out for now.
- Add the Kelvin resistors on pins 15 and 16, and Rcc 10k + Ccc 10 nF between pin 3 and pin 15.

Test with the adapter plugged in. Pin 4 should be about 0.5 V. The average of drv should read somewhere between 0 and 12 V, which means there are pulses. If drv is exactly 12.6 V or exactly 0 V there are no pulses.

## 3. Step B, gate driver

- Rb 100 Ω from drv to the joined bases of Qn and Qp.
- Qn 2N2222 with its collector on vin and its emitter on node N007. Qp BD140 (E-C-B) with its collector on PGND and its emitter on N007. Check the pin order of the 2N2222 in the datasheet of its own package.
- Rg 10 Ω from N007 to the M1 gate. Do not insert M1 yet.

Test. The average of N007 should also be between 0 and 12 V, similar to drv.

## 4. Step C, crowbar

The crowbar goes in before the power stage, so that it protects against a broken feedback wire from the first power-up.

- TL431 in DIP-8, 1 = K, 8 = REF, 2/3/6/7 = A (A to GND).
- Ra 12.7k (10k + 2.7k) from out to the TL431 REF. Rb2 10k from REF to GND. Cr 1 nF from REF to GND.
- R1c 1k from out to the TL431 K.
- Qc BD140 with its emitter on out, its base on the TL431 K, and its collector through Rc 100 Ω to the BT151 gate.
- Rgk 1k from the BT151 gate to GND.
- BT151 (1 = K, 2 = A, 3 = G) with A on out and K on GND, not PGND.

## 5. Step D, power stage

- Rcl 0.2 Ω (2 x 0.1 Ω in series) from vin to node src. M1 IRF9Z24N (G-D-S) with its source on src and its drain on sw.
- Qcl BD140 with its emitter on vin, its base on node qb and its collector through Rccl 1k to pin 4. Rbcl 470 Ω from qb to src. Ccl 1 nF from vin to qb.
- D1 1N5822 with the anode (unbanded end) on PGND and the cathode (banded end) on sw. Keep the Cin, M1, D1 triangle small.
- L1 100 µH (the 1.8 A one) from sw to out1. Cout 100 µF from out1 to GND.
- L2 3.3 µH from out1 to out. C2 2 x 100 µF in parallel from out to GND. Rbleed 470 Ω from out to GND.
- Rt1 100k from out1 to pin 1. Do not forget this one, without it the output rises and fires the crowbar.

## 6. First power-up

1. No load except Rbleed. A 1 A fuse. A multimeter between out and GND.
2. Turn the pot to zero and plug in. The output should stay at 0 V. Then turn the pot up slowly. The output should follow the pot from 0 V to about 5.0 V (4.75 to 5.25 V because of the REF tolerance). If anything is wrong (0 V, 12 V, a blown fuse, a part getting hot), unplug at once.
3. Unplug and connect the 10 Ω power resistor between out and GND, off the breadboard, in the air.
4. Plug in with the pot at the top. The simulation expects 4.99 V at the output, 0.24 A from the adapter and about 25 mV between GND and PGND. More than 40 mV means extra resistance in the sense path.
5. After a minute, touch the MOSFET, the diode and the inductor with the back of the hand. Warm is normal. If one is too hot to touch, unplug.

## 7. Differences of the adjustable version

Compared with the fixed 5 V schematic, these are the changes.

- There is no trimmer and no fixed 11k. Rr1 is 47k instead of 39k + 2.2k, with Rr3 5.1k below it.
- The top end of Rss is disconnected from REF and goes to the pot wiper. The pot ends go to REF and GND.
- Start-up hold. Ch 100 nF from REF to node hy, Rh 47k from hy to GND. Qh1 2N2222 with base and collector on hy and the emitter on pin 1. Qh2 2N2222 with base and collector on GND and the emitter on hy.
- Expected with the 10 Ω load is 4.99 V with the pot at the top, 2.47 V in the middle and 0 V at zero.
