//
//  SubtasksView.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import SwiftUI
import CoreData


struct SubtasksView: View {
    
    let task: Any
    @State var isAddingTask: Bool = false
    @StateObject private var viewModel: SubtasksViewModel
    
    @State private var newTaskName: String = ""
    @State private var isAddingSubtask: Bool = false
    
    init(task: Any) {
        self.task = task
        _viewModel = StateObject(wrappedValue: SubtasksViewModel(task: task))
    }
    
    var body: some View {
        VStack{
            
            makeMainTaskDetails()
            
            if !viewModel.subtasks.isEmpty {
//                List{
//                    ForEach(Array(viewModel.subtasks.enumerated()), id: \.offset) { _, subtask in
//                        makeSubtaskRow(subtask: subtask)
//                    }
//                    .padding()
//                }
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(viewModel.subtasks.enumerated()), id: \.offset) { _, subtask in
                            makeSubtaskRow(subtask: subtask)
                        }
                    }
                    .padding()
                }
            } else {
                Spacer()
                Text("No subtasks yet. Add one!")
                Spacer()
            }
            
            if isAddingTask {
                makeAddForm()
            }
            if !isAddingTask {
                Button {
                    isAddingTask.toggle()
                } label: {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.gray.opacity(0.8))
                        .clipShape(Circle())
                        .shadow(color: Color.gray.opacity(0.3), radius: 3, x: 0, y: 2)
                }
            }
        }.navigationTitle("Subtasks")
        
    }
    
    @ViewBuilder
    func makeMainTaskDetails() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.getTaskName(task))
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            if let dueDate = viewModel.getTaskDueDate(task) {
                Text("Due: \(dueDate, style: .date)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.red.opacity(0.3), Color.red.opacity(0.1)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
    }
    
    
    @ViewBuilder
    private func makeSubtaskRow(subtask: Any) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.getSubtaskName(subtask))
                    .font(.headline)
                    .foregroundColor(viewModel.getSubtaskDone(subtask) ? .white.opacity(0.8) : .black)
                    .padding(.top, 5)
                
                Spacer()
                
                if let dueDate = viewModel.getTaskDueDate(task), dueDate > Date(), !viewModel.getSubtaskDone(subtask){
                    HStack(spacing: 8) {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 14))
                        
                        Toggle("Сповіщення", isOn: Binding(
                            get: { viewModel.getSubtaskNotificationEnabled(subtask) },
                            set: { viewModel.toggleNotification(for: task, and: subtask, enabled: $0) }
                        ))
                        .toggleStyle(SwitchToggleStyle(tint: .black))
                        .labelsHidden()
                    }
                }
            }
            
            Spacer()

            
            VStack{
                Spacer()
                Toggle("", isOn: Binding(
                    get: { viewModel.getSubtaskDone(subtask) },
                    set: { _ in viewModel.toggleDone(subtask: subtask) }
                ))
                .toggleStyle(iOSCheckboxToggleStyle())
                .labelsHidden()
                .foregroundColor(viewModel.getSubtaskDone(subtask) ? .white.opacity(0.5) : .black.opacity(0.8))
                Spacer()
            }
            
            
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(viewModel.getSubtaskDone(subtask) ? Color.gray.opacity(0.5) : Color.white.opacity(0.8))
        .cornerRadius(12)
        .shadow(color: viewModel.getSubtaskDone(subtask) ? .black.opacity(0.2) : .red.opacity(0.5), radius: 4, x: 0, y: 2)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                viewModel.deleteSubtask(subtask: subtask)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    @ViewBuilder
    func makeAddForm() -> some View {
        HStack{
            Button(action: {
                isAddingTask.toggle()
                newTaskName = ""
            }) {
                TasksView().makeButtonIcon("arrow.left")
            }
            .padding(12)
            
            Spacer()
        }
        
        VStack(spacing: 12) {
            TextField("Enter task name...", text: $newTaskName)
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
            
            Button(action: {
                guard !newTaskName.isEmpty else { return }
                viewModel.addSubtask(name: newTaskName)
                newTaskName = ""
                isAddingSubtask = false
            }) {
                Image(systemName: "plus")
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color.gray.opacity(0.8))
                    .clipShape(Circle())
            }
        }
        .padding()
        .background(Color.white.opacity(0.2))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
