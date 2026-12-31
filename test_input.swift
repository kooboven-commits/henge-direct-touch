// SPDX-License-Identifier: GPL-2.0-or-later
import Foundation
import CoreGraphics

@main struct TouchTests {
    static let r = CGRect(x: 80, y: 40, width: 800, height: 600)
    static let p = CGPoint(x: 480, y: 340)
    static let center = TabletSample(x: 16384, y: 16384)
    static func shift(_ points: [CGPoint], _ x: CGFloat, _ y: CGFloat) -> [CGPoint] {
        points.map { CGPoint(x: $0.x + x, y: $0.y + y) }
    }
    static func main() {
        var input = DirectTouchInput()
        let press = TouchOutput.tablet(center.pressing(1))
        let release = TouchOutput.tablet(center)
        let right = TouchOutput.tablet(center.pressing(2))
        precondition(input.begin([.zero], in: r, at: 0).isEmpty)
        precondition(input.end([.zero], at: 0.1).isEmpty)
        precondition(input.begin([p], in: r, at: 1) == [release])
        precondition(input.move([CGPoint(x:481,y:344)], at:1.02).isEmpty)
        precondition(input.end([p], at:1.05) == [press,release])
        let near = CGPoint(x: 490, y:345)
        precondition(input.begin([near], in:r, at:1.18) == [release])
        precondition(input.end([near], at:1.23) == [press,release])
        precondition(input.end([p], at:1.25).isEmpty)
        let zoom = CGRect(x:-400,y:-300,width:1600,height:1200)
        precondition(DirectTouchInput.sample(CGPoint(x:400,y:300), in:zoom) == center)
        precondition(DirectTouchInput.sample(.zero, in: .zero) == nil)
        for i in 0...100 {
            let u = CGFloat(i)/100
            let s = DirectTouchInput.sample(CGPoint(x:80+800*u,y:640-600*u), in:r)!
            precondition(abs(s.x + s.y - 32767) <= 1)
        }
        _ = input.begin([p], in:r, at:2)
        input.hold()
        precondition(input.mode == .held)
        precondition(input.end([p],at:2.5) == [right,release])
        _ = input.begin([p], in:r, at:3)
        input.hold()
        let edge = TabletSample(x:32767,y:0)
        precondition(input.move([CGPoint(x:990,y:-1)], at:3.5) == [press,.tablet(edge.pressing(1))])
        precondition(input.cancel(at:3.6) == [.tablet(edge)])
        precondition(input.cancel(at:3.7).isEmpty)
        for pen in [true,false] {
            input.options.immediateDrag = !pen
            _ = input.begin([p], in:r, at:4, pencil:pen)
            let stroke = input.move([near], at:4.05)
            precondition(stroke.count == 2 && stroke[0] == press)
            precondition(input.end([near], at:4.08) == [.tablet(DirectTouchInput.sample(near, in:r)!)])
        }
        print("PASS: absolute coordinates, zoom, double-tap lock, context, drag, interruption, pen")
        input.options = TouchOptions()
        for flip in [true,false] {
            input.options.reverse = flip
            _ = input.begin([p], in:r, at:6)
            precondition(input.move([CGPoint(x:480,y:331)], at:6.1).isEmpty)
            let wheel = input.move([CGPoint(x:480,y:311)], at:6.2)
            var expected = center
            expected.wheel = flip ? -2 : 2
            precondition(wheel == [.tablet(expected)])
            precondition(input.end([CGPoint(x:480,y:311)], at:6.3).isEmpty)
        }
        input.options = TouchOptions()
        let flick = CGPoint(x:480,y:230)
        for stop in [false,true] {
            _ = input.begin([p], in:r, at:8)
            _ = input.end([flick], at:8.08)
            precondition(input.isGliding)
            precondition(!input.tick(at:8.1).isEmpty)
            if stop {
                _ = input.begin([p], in:r, at:8.2)
                precondition(input.end([p], at:8.22).isEmpty)
            } else {
                for i in 1...90 { _ = input.tick(at:8.1 + Double(i)/60) }
            }
            precondition(input.mode == .idle)
        }
        print("PASS: scroll direction, flick decay, tap-to-stop without click")
        let pair = [CGPoint(x:380,y:340),CGPoint(x:580,y:340)]
        let pinch = [CGPoint(x:440,y:340),CGPoint(x:520,y:340)]
        let rotate = [CGPoint(x:480,y:240),CGPoint(x:480,y:440)]
        let triple = pair + [CGPoint(x:480,y:340)]
        let four = pair + rotate
        _ = input.begin([pair[0]], in:r, at:10)
        precondition(input.addContacts(pair,at:10.01) == [release])
        precondition(!input.canHold)
        precondition(input.end(pair,at:10.09) == [right,release])
        for (start,end) in [(pair,pinch),(pair,rotate),(pair,shift(pair,20,-60)),(four, pinch + rotate)] {
            _ = input.begin(start, in:r, at:11)
            let motion = input.move(end,at:11.1)
            precondition(motion.count == 2)
            guard case .pad(let a) = motion[0], case .pad(let b) = motion[1] else { fatalError("missing pad") }
            precondition(a.phase == .down && b.phase == .move && b.timestamp > a.timestamp)
            precondition(a.points.count == start.count && b.points == TouchFrame.sensor(end,in:r))
            let up = input.end(end,at:11.15)
            precondition(up == [.pad(TouchFrame(phase:.up,points:b.points,time:11.15))])
            precondition(input.end([p], at:11.17).isEmpty)
        }
        let ax = TouchFrame.sensor(pair, in:r), ay = TouchFrame.sensor(rotate, in:r)
        precondition(abs((ax[1].x-ax[0].x)-(ay[1].y-ay[0].y)) <= 1)
        _ = input.begin(pair,in:r,at:12)
        _ = input.move(rotate,at:12.05)
        precondition(input.cancel(at:12.06).count == 1)
        precondition(input.cancel(at:12.08).isEmpty)
        print("PASS: independent pinch and rotation, two-finger pan, four-finger span, final lift and cancel")

        let directions: [(CGFloat,CGFloat,TouchCommand)] = [
            (0,-72,.mission), (2,68,.windows),(-64,-5,.nextSpace),(70,3,.previousSpace)]
        for (dx,dy,expected) in directions {
            _ = input.begin(triple,in:r,at:13)
            let final = shift(triple,dx,dy)
            precondition(input.move(final,at:13.12) == [.command(expected)])
            precondition(input.end(final,at:13.2).isEmpty)
        }
        _ = input.begin(triple,in:r,at:14)
        precondition(input.end(triple,at:14.1) == [.command(.keyboard)])
        _ = input.begin(four,in:r,at:14.4)
        precondition(input.end(four,at:14.51) == [.command(.controls)])
        _ = input.begin(four + [p],in:r,at:14.6)
        precondition(input.end(four + [p],at:14.7).isEmpty)
        let closed = pinch + [p]
        _ = input.begin(triple,in:r,at:15)
        precondition(input.end(closed,at:15.18).isEmpty)
        input.options.editing = true
        for (start,end,cmd) in [(triple,closed,TouchCommand.copy),(closed,triple,.paste),
                                (triple,shift(triple,-60,0),.undo),(triple,shift(triple,60,0),.redo)] {
            _ = input.begin(start,in:r,at:16)
            precondition(input.end(end,at:16.2) == [.command(cmd)])
        }
        _ = input.begin([CGPoint(x:480,y:49)], in:r,at:17)
        precondition(input.end([CGPoint(x:480,y:118)], at:17.1) == [.command(.search)])
        _ = input.begin([CGPoint(x:830,y:51)],in:r,at:18)
        precondition(input.end([CGPoint(x:825,y:118)],at:18.1) == [.command(.palette)])
        _ = input.begin([CGPoint(x:870,y:320)],in:r,at:19)
        let edgeSwipe = input.end([CGPoint(x:795,y:320)], at:19.2)
        precondition(edgeSwipe.count == 8)
        guard case .pad(let last) = edgeSwipe.last else { fatalError("missing final frame") }
        precondition(last.phase == .up)
        for command in TouchCommand.allCases {
            let keys = command.keys
            if [.controls,.palette,.keyboard].contains(command) { precondition(keys.isEmpty) }
            else {
                precondition(keys.count >= 1 && keys.count <= 3 && keys.last! < 0xe0)
                precondition(keys.dropLast().allSatisfy { $0 >= 0xe0 && $0 <= 0xe7 })
            }
        }
        print("PASS: three-finger actions, optional editing, toolbar rescue, edges and HID shortcut shapes")
    }
}
