//
//  TasksView.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 12.10.2025.
//

import SwiftUI
import CoreData
import LocalAuthentication

struct TasksView: View {
    
    @State var newTaskName: String = ""
    @State var dueDate: Date = Date()
    @State var isHidden: Bool = false
    @State var isAddingTask: Bool = false
    
    @State var isVerified: Bool = false
    
    @StateObject private var viewModel = TasksViewModel.shared
    
    var body: some View {
        makeTasksView()
    }
    
    @ViewBuilder
    func makeTasksView() -> some View {
        NavigationView {
            VStack {
                if (!viewModel.tasks.isEmpty){
//                    List{
//                        ForEach(Array(viewModel.tasks.enumerated()), id: \.offset) { _, task in
//                            makeContainer(for: task)
//                        }
//                        .padding()
//                    }
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(viewModel.tasks.enumerated()), id: \.offset) { _, task in
                                if viewModel.getTaskIsHidden(task) && !isVerified {
                                    makeContainer(for: task)
                                        .opacity(0.6)
                                } else {
                                    NavigationLink(destination: SubtasksView(task: task)) {
                                        makeContainer(for: task)
                                    }
                                }
                            }

                        }
                        .padding()
                    }
                }else{
                    Spacer()
                    Text("You don't have any tasks yet. Add one!")
                    Spacer()
                }
                
                if isAddingTask {
                    makeAddForm()
                }
            }
            
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    makeAddButton()
                }
            }
        }
    }
    
    @ViewBuilder
    func makeContainer(for task: Any) -> some View {
        HStack(alignment: .top) {
            if !(viewModel.getTaskIsHidden(task) && !isVerified) {
                VStack(alignment: .leading, spacing: 4) {
                    if let dueDate = viewModel.getTaskDueDate(task) {
                        Text(viewModel.getTaskName(task) == "secret" ? viewModel.getSecretTaskName(dueDate) : viewModel.getTaskName(task))
                            .font(.headline)
                            .foregroundColor(viewModel.getTaskDone(task) ? .white.opacity(0.8) : .black)
                        
                        Text(dueDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .foregroundColor(viewModel.getTaskDone(task) ? .white.opacity(0.5) : .black.opacity(0.8))
                    }
                    
                    if let dueDate = viewModel.getTaskDueDate(task), dueDate > Date(), !viewModel.getTaskDone(task) {
                        HStack(spacing: 8) {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.gray)
                                .font(.system(size: 14))
                            
                            Toggle("Сповіщення", isOn: Binding(
                                get: { viewModel.getTaskNotificationEnabled(task) },
                                set: { viewModel.toggleNotification(for: task, enabled: $0) }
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
                        get: { viewModel.getTaskDone(task) },
                        set: { _ in
                            viewModel.toggleDone(task: task)
                        }
                    ))
                    .toggleStyle(iOSCheckboxToggleStyle())
                    .labelsHidden()
                    .foregroundColor(viewModel.getTaskDone(task) ? .white.opacity(0.5) : .black.opacity(0.8))
                    Spacer()
                    
                }
            }
            else {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "eye.slash.fill")
                            .foregroundColor(.black)
                            .font(.title2)
                        Text("This task is hidden")
                            .font(.headline)
                            .foregroundColor(viewModel.getTaskDone(task) ? .white.opacity(0.8) : .black)
                    }
                    
                    Text("Verify your personality to unlock and manage hidden tasks")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Button(action: {
                        verifyPersonality()
                    }) {
                        HStack {
                            Image(systemName: "face.smiling.inverse")
                            Text("Verify Now")
                                .bold()
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.black.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(color: Color.black.opacity(0.4), radius: 4, x: 0, y: 2)
                    }
                }
            }

        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(viewModel.getTaskDone(task) ? Color.gray.opacity(0.5) : Color.white.opacity(0.8))
        .cornerRadius(12)
        .shadow(color: viewModel.getTaskDone(task) ? .black.opacity(0.2) : .red.opacity(0.5), radius: 4, x: 0, y: 2)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                viewModel.deleteTask(task: task)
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
                dueDate = Date()
            }) {
                makeButtonIcon("arrow.left")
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
            
            DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
            
            HStack {
                    Text("Hide task")
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { isHidden },
                        set: { _ in isHidden.toggle() }
                    ))
                    .toggleStyle(iOSCheckboxToggleStyle())
                    .foregroundColor(.black.opacity(0.8))
                }
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
            
            
            
            Button(action: {
                guard !newTaskName.isEmpty else { return }
                viewModel.addTask(name: newTaskName, dueDate: dueDate, isHidden: isHidden)
                newTaskName = ""
                dueDate = Date()
            }) {
                makeButtonIcon("plus")
            }
        }
        .padding()
        .background(Color.white.opacity(0.2))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    @ViewBuilder
    func makeAddButton() -> some View {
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
    }
    
    @ViewBuilder
    func makeButtonIcon(_ systemName: String) -> some View {
        Image(systemName: systemName)
            .foregroundColor(.white)
            .padding(8)
            .background(Color.gray.opacity(0.8))
            .clipShape(Circle())
            .shadow(color: Color.gray.opacity(0.3), radius: 3, x: 0, y: 2)
    }
    
    
    func verifyPersonality() {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            let message = error?.localizedDescription ?? "Can't evaluate policy"
            showAlert(title: "Error", message: message)
            return
        }
        
        Task {
            do {
                try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Verify your identity")
                isVerified = true
            } catch let error {
                isVerified = false
                showAlert(title: "Verification Failed", message: error.localizedDescription)
            }
        }
    }

    private func showAlert(title: String, message: String) {
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                rootVC.present(alert, animated: true)
            }
        }
    }

   
}
