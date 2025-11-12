//
//  OpeningView.swift
//  TrapScores
//
//  Created by Doxie Davis on 9/6/22.
//

import SwiftUI
import CoreData

struct OpeningTabView: View {
    
    @EnvironmentObject var roundsData: RoundsDataStack
    @Environment(\.dismiss) var dismiss
            
    var body: some View {
        NavigationStack(path: $roundsData.path) {
            TabView (selection: $roundsData.selection) {
                AllRoundsView()
                    .tabItem{
                        Image(systemName: "list.bullet")
                        Text("Rounds")
                    }
                    .tag(0)

                GraphView()
                    .tabItem{
                        Image(systemName: "chart.xyaxis.line")
                        Text("Graphs")
                    }
                    .tag(1)
                GetPositionView()
                    .tabItem{
                        Image(systemName: "plus.square.fill")
                        Text("New Round")
                    }
                    .tag(2)
                ScoringInfoView()
                    .tabItem{
                        Image(systemName: "questionmark.circle")
                        Text("Info")
                    }
                    .tag(3)
            }
            .accentColor(.blue)
            .navigationDestination(isPresented: $roundsData.posSelected, destination: {
                NewRoundView()
            })
            .navigationDestination(isPresented: $roundsData.roundComplete, destination: {
                EditView()
            })
        }
    }
    init() {
        UITabBar.appearance().scrollEdgeAppearance = UITabBarAppearance.init(idiom: .unspecified)
    }
}


struct OpeningTabView_Previews: PreviewProvider {
    static var previews: some View {
        OpeningTabView()
    }
}
