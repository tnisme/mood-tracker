import SwiftUI

struct CalendarContainerView: View {
    @ObservedObject var viewModel: DashboardViewModel
    let onDateSelect: (Date?) -> Void
    
    @Namespace private var namespace
    
    var body: some View {
        Group {
            if viewModel.zoomLevel == .year {
                YearCalendarView(
                    viewModel: viewModel,
                    namespace: namespace,
                    onMonthTap: { month in
                        withAnimation(.easeInOut(duration: 0.3)) {
                            viewModel.displayedMonth = month
                            viewModel.zoomLevel = .month
                        }
                    }
                )
                .contentShape(Rectangle())
                .gesture(
                    MagnificationGesture()
                        .onEnded { value in
                            if value > 1.2 {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    viewModel.zoomLevel = .month
                                }
                            }
                        }
                )
            } else {
                MonthListCalendarView(
                    viewModel: viewModel,
                    namespace: namespace,
                    onDateTap: onDateSelect
                )
                .contentShape(Rectangle())
                .gesture(
                    MagnificationGesture()
                        .onEnded { value in
                            if value < 0.8 {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    viewModel.zoomLevel = .year
                                }
                            }
                        }
                )
            }
        }
    }
}
