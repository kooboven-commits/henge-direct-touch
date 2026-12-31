// SPDX-License-Identifier: GPL-2.0-or-later
import Foundation
import CoreGraphics

@main struct TouchTests {
    static func main() {
        var input = DirectTouchInput()
        let r = CGRect(x: 80, y: 40, width: 800, height: 600)
        let p = CGPoint(x: 480, y: 340)
        let center = TabletSample(x: 16384, y: 16384)
        precondition(input.begin(.zero, in: r, pencil: false).isEmpty)
        precondition(input.end().isEmpty)
        precondition(input.begin(p, in: r, pencil: false) == [center])
        precondition(input.move(CGPoint(x: 481,y: 344)).isEmpty)
        precondition(input.end() == [center.pressing(1), center])
        precondition(input.end().isEmpty)
        let zoom = CGRect(x: -400, y: -300, width: 1600, height: 1200)
        precondition(DirectTouchInput.sample(CGPoint(x:400,y:300), in:zoom) == center)
        precondition(DirectTouchInput.sample(.zero, in: .zero) == nil)
        for i in 0...100 {
            let u = CGFloat(i)/100
            let s = DirectTouchInput.sample(CGPoint(x:80+800*u,y:640-600*u), in:r)!
            precondition(abs(s.x + s.y - 32767) <= 1)
        }
        _ = input.begin(p, in: r, pencil: false)
        precondition(input.hold() == [center.pressing(1)])
        let edge = TabletSample(x: 32767, y: 0)
        precondition(input.move(CGPoint(x: 990,y: -1)) == [edge.pressing(1)])
        precondition(input.cancel() == [edge])
        precondition(input.cancel().isEmpty)
        _ = input.begin(p, in:r, pencil:true)
        let stroke = input.move(CGPoint(x:500,y:340))
        precondition(stroke.count == 2 && stroke[0] == center.pressing(1))
        precondition(input.end() == [stroke[1].pressing(0)])
        _ = input.begin(p, in:r, pencil:false)
        _ = input.second(p)
        precondition(input.hold().isEmpty)
        precondition(input.end() == [center.pressing(2),center])
        _ = input.begin(p, in:r, pencil:false)
        _ = input.second(p)
        _ = input.suppress()
        precondition(input.end().isEmpty)
        for flip in [true,false] {
            input.flipScroll = flip
            _ = input.begin(p, in:r, pencil:false)
            precondition(input.move(CGPoint(x:480,y:331)).isEmpty)
            let wheel = input.move(CGPoint(x:480,y:311))
            precondition(wheel.count == 1 && wheel[0].wheel == (flip ? -2 : 2))
            precondition(wheel[0].x == center.x && wheel[0].y == center.y)
            precondition(input.end().isEmpty)
        }
        print("PASS: direct taps, scaling, black bars, zoom, right-click, scroll, pen, cancellation")
    }
}
