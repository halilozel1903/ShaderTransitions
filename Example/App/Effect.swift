import ShaderTransitions
import SwiftUI

/// The built-in transitions, each with the postcard that shows it best.
enum Effect: String, CaseIterable, Identifiable {
    case dissolve, ripple, pixelate, swirl, glitch, iris, blinds, wave

    var id: Self { self }

    var title: String { rawValue.capitalized }

    var transition: ShaderTransition {
        switch self {
        case .dissolve: .dissolve()
        case .ripple: .ripple()
        case .pixelate: .pixelate()
        case .swirl: .swirl()
        case .glitch: .glitch()
        case .iris: .iris(ringWidth: 6, ringColor: Color(red: 1, green: 0.84, blue: 0.36))
        case .blinds: .blinds()
        case .wave: .wave()
        }
    }

    var card: Postcard {
        switch self {
        case .dissolve: .lighthouse
        case .ripple: .sailing
        case .pixelate: .balloons
        case .swirl: .aurora
        case .glitch: .city
        case .iris: .volcano
        case .blinds: .tulips
        case .wave: .desert
        }
    }
}

/// Eight places that don't exist. The pictures are drawn by Example/Tools/draw_art.py.
enum Postcard: String, CaseIterable, Identifiable {
    case lighthouse, desert, aurora, balloons, city, sailing, volcano, tulips

    var id: Self { self }

    var place: String {
        switch self {
        case .lighthouse: "Cape Marrow"
        case .desert: "Redstone Flats"
        case .aurora: "Lake Ysel"
        case .balloons: "Green Hollow"
        case .city: "Port Larkin"
        case .sailing: "Amber Bay"
        case .volcano: "Mount Kaleo"
        case .tulips: "Windmill Row"
        }
    }

    /// The next one, back to the first after the last.
    var next: Postcard {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }
}

struct PostcardView: View {
    let card: Postcard

    var body: some View {
        Image(card.rawValue)
            .resizable()
            .aspectRatio(3 / 4, contentMode: .fit)
            .accessibilityLabel(card.place)
    }
}
