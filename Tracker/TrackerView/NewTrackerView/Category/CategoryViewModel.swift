import Foundation

final class CategoryViewModel {
    var categories: [IsSelectedCategory] = [] {
        didSet {
            onCategoryChanged?(())
        }
    }
    
    private let trackerCategoryStore = TrackerCategoryStore()
    
    var onCategoryChanged: Binding<Void>?
    
    func setDelegate() {
        trackerCategoryStore.delegate = self
        loadCategories()
    }
    
    private func loadCategories() {
        let trackerCategories = trackerCategoryStore.trackerCategories
        categories = convertCategories(categories: trackerCategories)
    }
    
    func convertCategories(categories: [TrackerCategory]) -> [IsSelectedCategory] {
        let isSelectedCategory = categories.map {
            IsSelectedCategory(name: $0.title, isSelect: false)
        }
        return isSelectedCategory
    }
    
    func renameCategory(index: Int, newName: String) {
        let oldName = categories[index].name
        do {
            try trackerCategoryStore.renameCategory(category: oldName, newTitle: newName)
        } catch {
            print(error.localizedDescription)
        }
        //loadCategories()
    }
    
    func createNewCategory(name: String) {
        do {
            try trackerCategoryStore.createNewCategory(name: name)
        } catch {
            print(error.localizedDescription)
        }
        //loadCategories()
    }
    
    func deleteCategory(name: String) {
        do {
            try trackerCategoryStore.deleteCategory(category: name)
        } catch {
            print(error.localizedDescription)
        }
        //loadCategories()
    }
}

extension CategoryViewModel: TrackerCategoryStoreDelegate {
    func didUpdate() {
        self.loadCategories()
    }
}
