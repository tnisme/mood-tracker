import SwiftUI

struct YearCalendarView: View {
    @ObservedObject var viewModel: DashboardViewModel
    var namespace: Namespace.ID
    let onMonthTap: (Date) -> Void
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(viewModel.monthsInDisplayedYear, id: \.self) { monthStart in
                Button {
                    onMonthTap(monthStart)
                } label: {
                    YearMonthMiniView(
                        monthStart: monthStart,
                        calendar: .current,
                        viewModel: viewModel
                    )
                    .matchedGeometryEffect(id: monthStart, in: namespace, isSource: true)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
