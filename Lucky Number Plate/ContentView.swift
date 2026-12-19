import SwiftUI

// MARK: - SETTINGS STORE
class SettingsStore: ObservableObject {
    @Published var isArabic: Bool {
        didSet {
            UserDefaults.standard.set(isArabic, forKey: "isArabic")
        }
    }
    
    init() {
        self.isArabic = UserDefaults.standard.bool(forKey: "isArabic")
    }
}

// MARK: - LUCKY PLATE MODEL
struct LuckyPlate: Identifiable, Codable, Equatable {
    var id = UUID()
    var imageData: Data? = nil
    
    // Section 1 - Basic Info (6)
    var plateNumber = "", plateType = "", plateColor = "", issuingCity = "", issueYear = "", ownerName = ""
    
    // Section 2 - Vehicle Info (6)
    var vehicleMake = "", vehicleModel = "", vehicleYear = "", vehicleColor = "", chassisNumber = "", engineNumber = ""
    
    // Section 3 - Lucky Details (6)
    var luckyScore = "", luckyReason = "", astrologerName = "", predictionDate = "", fortuneLevel = "", notes = ""
    
    // Section 4 - Registration Details (6)
    var registrationNumber = "", registrationDate = "", registrationOffice = "", insuranceCompany = "", insuranceExpiry = "", roadTaxExpiry = ""
    
    // Section 5 - Owner Contact (6)
    var ownerAddress = "", ownerPhone = "", ownerEmail = "", emergencyContact = "", alternatePhone = "", socialProfile = ""
}

// MARK: - PLATE STORE
class PlateStore: ObservableObject {
    @Published var plates: [LuckyPlate] = [] {
        didSet { save() }
    }
    
    let key = "LuckyPlates"
    
    init() { load() }
    
    func add(_ plate: LuckyPlate) { plates.append(plate) }
    func delete(at offsets: IndexSet) { plates.remove(atOffsets: offsets) }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(plates) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([LuckyPlate].self, from: data) {
            plates = decoded
        }
    }
}



// MARK: - IMAGE PICKER
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> some UIViewController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - SHARE VIEW
struct ActivityView: UIViewControllerRepresentable {
    var activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - ADD PLATE VIEW (Improved UI)
@available(iOS 15.0, *)
struct AddPlateView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settings: SettingsStore
    var onSave: (LuckyPlate) -> Void
    
    @State private var plate = LuckyPlate()
    @State private var image: UIImage?
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Image Section
                    VStack {
                        if let image = image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 180)
                                .cornerRadius(12)
                        } else {
                            Image(systemName: "photo.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .foregroundColor(.blue.opacity(0.6))
                        }
                        Button(action: { showingImagePicker = true }) {
                            Label(settings.isArabic ? "اختر صورة" : "Select Image", systemImage: "photo.on.rectangle")
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Basic Info Section
                    SectionCard(title: settings.isArabic ? "المعلومات الأساسية" : "Basic Info", icon: "number") {
                        TextField(settings.isArabic ? "رقم اللوحة" : "Plate Number", text: $plate.plateNumber)
                        TextField(settings.isArabic ? "نوع اللوحة" : "Plate Type", text: $plate.plateType)
                        TextField(settings.isArabic ? "لون اللوحة" : "Plate Color", text: $plate.plateColor)
                        TextField(settings.isArabic ? "مدينة الإصدار" : "Issuing City", text: $plate.issuingCity)
                        TextField(settings.isArabic ? "سنة الإصدار" : "Issue Year", text: $plate.issueYear)
                        TextField(settings.isArabic ? "اسم المالك" : "Owner Name", text: $plate.ownerName)
                    }
                    
                    // Vehicle Info Section
                    SectionCard(title: settings.isArabic ? "معلومات السيارة" : "Vehicle Info", icon: "car") {
                        TextField(settings.isArabic ? "الماركة" : "Make", text: $plate.vehicleMake)
                        TextField(settings.isArabic ? "الموديل" : "Model", text: $plate.vehicleModel)
                        TextField(settings.isArabic ? "سنة الصنع" : "Year", text: $plate.vehicleYear)
                        TextField(settings.isArabic ? "اللون" : "Color", text: $plate.vehicleColor)
                        TextField(settings.isArabic ? "رقم الشاصي" : "Chassis Number", text: $plate.chassisNumber)
                        TextField(settings.isArabic ? "رقم المحرك" : "Engine Number", text: $plate.engineNumber)
                    }
                    
                    // Lucky Details Section
                    SectionCard(title: settings.isArabic ? "تفاصيل الحظ" : "Lucky Details", icon: "star.fill") {
                        TextField(settings.isArabic ? "درجة الحظ" : "Lucky Score", text: $plate.luckyScore)
                        TextField(settings.isArabic ? "السبب" : "Reason", text: $plate.luckyReason)
                        TextField(settings.isArabic ? "اسم المنجم" : "Astrologer", text: $plate.astrologerName)
                        TextField(settings.isArabic ? "تاريخ التنبؤ" : "Prediction Date", text: $plate.predictionDate)
                        TextField(settings.isArabic ? "مستوى الحظ" : "Fortune Level", text: $plate.fortuneLevel)
                        TextField(settings.isArabic ? "ملاحظات" : "Notes", text: $plate.notes)
                    }
                    
                    // Registration Details Section
                    SectionCard(title: settings.isArabic ? "تفاصيل التسجيل" : "Registration Details", icon: "doc.text.fill") {
                        TextField(settings.isArabic ? "رقم التسجيل" : "Reg Number", text: $plate.registrationNumber)
                        TextField(settings.isArabic ? "تاريخ التسجيل" : "Reg Date", text: $plate.registrationDate)
                        TextField(settings.isArabic ? "مكتب التسجيل" : "Reg Office", text: $plate.registrationOffice)
                        TextField(settings.isArabic ? "شركة التأمين" : "Insurance Company", text: $plate.insuranceCompany)
                        TextField(settings.isArabic ? "انتهاء التأمين" : "Insurance Expiry", text: $plate.insuranceExpiry)
                        TextField(settings.isArabic ? "انتهاء ضريبة الطريق" : "Road Tax Expiry", text: $plate.roadTaxExpiry)
                    }
                    
                    // Owner Contact Section
                    SectionCard(title: settings.isArabic ? "بيانات المالك" : "Owner Contact", icon: "person.crop.circle.fill") {
                        TextField(settings.isArabic ? "العنوان" : "Address", text: $plate.ownerAddress)
                        TextField(settings.isArabic ? "الهاتف" : "Phone", text: $plate.ownerPhone)
                        TextField(settings.isArabic ? "البريد الإلكتروني" : "Email", text: $plate.ownerEmail)
                        TextField(settings.isArabic ? "جهة اتصال الطوارئ" : "Emergency Contact", text: $plate.emergencyContact)
                        TextField(settings.isArabic ? "هاتف بديل" : "Alternate Phone", text: $plate.alternatePhone)
                        TextField(settings.isArabic ? "حساب التواصل الاجتماعي" : "Social Profile", text: $plate.socialProfile)
                    }
                    
                    // Save Button
                    Button(action: {
                        if let img = image { plate.imageData = img.jpegData(compressionQuality: 0.8) }
                        onSave(plate)
                        dismiss()
                    }) {
                        Label(settings.isArabic ? "حفظ" : "Save", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle(settings.isArabic ? "إضافة لوحة" : "Add Plate")
            .sheet(isPresented: $showingImagePicker) { ImagePicker(image: $image) }
        }
    }
}

// MARK: - REUSABLE SECTION CARD
struct SectionCard<Content: View>: View {
    var title: String
    var icon: String
    let content: () -> Content
    
    init(title: String, icon: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(.blue)
            VStack(spacing: 10, content: content)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
        }
        .padding(.horizontal)
    }
}

// MARK: - PLATE DETAIL VIEW
struct PlateDetailView: View {
    var plate: LuckyPlate
    @EnvironmentObject var settings: SettingsStore
    @State private var showingShare = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // Plate Image
                if let imageData = plate.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 220)
                        .cornerRadius(20)
                        .shadow(radius: 6)
                        .padding(.horizontal)
                }
                
                // Sections
                SectionCard(title: settings.isArabic ? "المعلومات الأساسية" : "Basic Info", icon: "info.circle.fill") {
                    InfoRowIcon(title: settings.isArabic ? "رقم اللوحة" : "Plate Number", value: plate.plateNumber, icon: "number")
                    InfoRowIcon(title: settings.isArabic ? "نوع اللوحة" : "Type", value: plate.plateType, icon: "tag.fill")
                    InfoRowIcon(title: settings.isArabic ? "لون اللوحة" : "Color", value: plate.plateColor, icon: "paintpalette.fill")
                    InfoRowIcon(title: settings.isArabic ? "مدينة الإصدار" : "City", value: plate.issuingCity, icon: "building.2.fill")
                    InfoRowIcon(title: settings.isArabic ? "سنة الإصدار" : "Year", value: plate.issueYear, icon: "calendar")
                    InfoRowIcon(title: settings.isArabic ? "المالك" : "Owner", value: plate.ownerName, icon: "person.fill")
                }
                
                SectionCard(title: settings.isArabic ? "معلومات السيارة" : "Vehicle Info", icon: "car.fill") {
                    InfoRowIcon(title: settings.isArabic ? "الماركة" : "Make", value: plate.vehicleMake, icon: "gearshape.fill")
                    InfoRowIcon(title: settings.isArabic ? "الموديل" : "Model", value: plate.vehicleModel, icon: "wrench.fill")
                    InfoRowIcon(title: settings.isArabic ? "سنة الصنع" : "Year", value: plate.vehicleYear, icon: "calendar")
                    InfoRowIcon(title: settings.isArabic ? "اللون" : "Color", value: plate.vehicleColor, icon: "paintpalette.fill")
                    InfoRowIcon(title: settings.isArabic ? "الشاصي" : "Chassis", value: plate.chassisNumber, icon: "rectangle.stack.fill")
                    InfoRowIcon(title: settings.isArabic ? "المحرك" : "Engine", value: plate.engineNumber, icon: "bolt.fill")
                }
                
                SectionCard(title: settings.isArabic ? "تفاصيل الحظ" : "Lucky Details", icon: "star.fill") {
                    InfoRowIcon(title: settings.isArabic ? "درجة الحظ" : "Score", value: plate.luckyScore, icon: "star.circle.fill")
                    InfoRowIcon(title: settings.isArabic ? "السبب" : "Reason", value: plate.luckyReason, icon: "questionmark.circle.fill")
                    InfoRowIcon(title: settings.isArabic ? "اسم المنجم" : "Astrologer", value: plate.astrologerName, icon: "person.crop.circle")
                    InfoRowIcon(title: settings.isArabic ? "تاريخ التنبؤ" : "Prediction Date", value: plate.predictionDate, icon: "calendar.circle.fill")
                    InfoRowIcon(title: settings.isArabic ? "مستوى الحظ" : "Fortune Level", value: plate.fortuneLevel, icon: "speedometer")
                    InfoRowIcon(title: settings.isArabic ? "ملاحظات" : "Notes", value: plate.notes, icon: "note.text")
                }
                
                SectionCard(title: settings.isArabic ? "التسجيل" : "Registration", icon: "doc.fill") {
                    InfoRowIcon(title: settings.isArabic ? "رقم التسجيل" : "Reg Number", value: plate.registrationNumber, icon: "number")
                    InfoRowIcon(title: settings.isArabic ? "تاريخ التسجيل" : "Reg Date", value: plate.registrationDate, icon: "calendar")
                    InfoRowIcon(title: settings.isArabic ? "مكتب التسجيل" : "Office", value: plate.registrationOffice, icon: "building.fill")
                    InfoRowIcon(title: settings.isArabic ? "شركة التأمين" : "Insurance", value: "\(plate.insuranceCompany) (\(plate.insuranceExpiry))", icon: "shield.fill")
                    InfoRowIcon(title: settings.isArabic ? "انتهاء ضريبة الطريق" : "Road Tax Expiry", value: plate.roadTaxExpiry, icon: "doc.text.fill")
                }
                
                SectionCard(title: settings.isArabic ? "بيانات المالك" : "Owner Contact", icon: "person.fill") {
                    InfoRowIcon(title: settings.isArabic ? "العنوان" : "Address", value: plate.ownerAddress, icon: "house.fill")
                    InfoRowIcon(title: settings.isArabic ? "الهاتف" : "Phone", value: plate.ownerPhone, icon: "phone.fill")
                    InfoRowIcon(title: settings.isArabic ? "البريد الإلكتروني" : "Email", value: plate.ownerEmail, icon: "envelope.fill")
                    InfoRowIcon(title: settings.isArabic ? "طوارئ" : "Emergency", value: plate.emergencyContact, icon: "exclamationmark.triangle.fill")
                    InfoRowIcon(title: settings.isArabic ? "هاتف بديل" : "Alternate", value: plate.alternatePhone, icon: "phone.arrow.right.fill")
                    InfoRowIcon(title: settings.isArabic ? "تواصل اجتماعي" : "Social", value: plate.socialProfile, icon: "person.2.fill")
                }
                
            }
            .padding(.vertical)
        }
        .navigationTitle(plate.plateNumber)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingShare.toggle() }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showingShare) {
            let info = """
            \(settings.isArabic ? "رقم اللوحة" : "Plate"): \(plate.plateNumber)
            \(settings.isArabic ? "نوع اللوحة" : "Type"): \(plate.plateType)
            \(settings.isArabic ? "المالك" : "Owner"): \(plate.ownerName)
            """
            ActivityView(activityItems: [info])
        }
    }
}

// MARK: - INFO ROW WITH ICON
struct InfoRowIcon: View {
    var title: String
    var value: String
    var icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 22)
            Text(title)
                .fontWeight(.semibold)
            Spacer()
            Text(value)
                .foregroundColor(.gray)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.001)) // tap effect support
        Divider()
    }
}



// MARK: - SETTINGS VIEW
struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                
                // Language Toggle Card
                VStack {
                    Label {
                        Toggle(isOn: $settings.isArabic) {
                            Text(settings.isArabic ? "العربية" : "English")
                                .font(.headline)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                    } icon: {
                        Image(systemName: "globe")
                            .font(.system(size: 30))
                            .foregroundColor(.blue)
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle(settings.isArabic ? "الإعدادات" : "Settings")
        }
    }
}
import SwiftUI

// MARK: - CONTENT VIEW
@available(iOS 15.0, *)
struct ContentView: View {
    @StateObject var store = PlateStore()
    @StateObject var carStore = CarStore()
    @StateObject var settings = SettingsStore()
    
    @State private var searchText = ""
    @State private var showingAdd = false
    @State private var showingSettings = false
    @State private var showingCarDetails = false
    
    var filteredPlates: [LuckyPlate] {
        if searchText.isEmpty { return store.plates }
        return store.plates.filter { $0.plateNumber.lowercased().contains(searchText.lowercased()) }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                
                // MARK: - Horizontal Plate Images
                if !filteredPlates.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(filteredPlates) { plate in
                                NavigationLink(destination: PlateDetailView(plate: plate).environmentObject(settings)) {
                                    if let data = plate.imageData, let uiImage = UIImage(data: data) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 150, height: 150)
                                            .clipped()
                                            .cornerRadius(15)
                                            .shadow(radius: 5)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 15)
                                                    .stroke(Color.blue.opacity(0.4), lineWidth: 2)
                                            )
                                            .scaleEffect(1.0)
                                            .hoverEffect(.lift)
                                    } else {
                                        Image(systemName: "car.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 150, height: 150)
                                            .foregroundColor(.blue)
                                            .cornerRadius(15)
                                            .shadow(radius: 5)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top)
                }
                
                // MARK: - Plate List
                List {
                    ForEach(filteredPlates) { plate in
                        NavigationLink(destination: PlateDetailView(plate: plate).environmentObject(settings)) {
                            HStack {
                                Image(systemName: "car.circle.fill")
                                    .resizable()
                                    .foregroundColor(.blue)
                                    .frame(width: 40, height: 40)
                                VStack(alignment: .leading) {
                                    Text(plate.plateNumber)
                                        .font(.headline)
                                    Text(plate.vehicleMake)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .onDelete(perform: store.delete)
                }
                .searchable(text: $searchText)
                .listStyle(.insetGrouped)
                
                // MARK: - Bottom Buttons
                HStack(spacing: 15) {
                    Button(action: { showingSettings.toggle() }) {
                        Label(settings.isArabic ? "الإعدادات" : "Settings", systemImage: "gearshape.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(12)
                    }
                    
                    Button(action: { showingCarDetails.toggle() }) {
                        Label(settings.isArabic ? "تفاصيل السيارة" : "Car Details", systemImage: "car.2.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
            }
            .navigationTitle(settings.isArabic ? "لوحات الحظ" : "Lucky Number Plates")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAdd.toggle() }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPlateView { newPlate in
                    store.add(newPlate)
                    showingAdd = false
                }
                .environmentObject(settings)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(settings)
            }
            .sheet(isPresented: $showingCarDetails) {
                CarContentView()
                    .environmentObject(settings)
            }
        }
        .environmentObject(settings)
    }
}

// MARK: - CAR MODEL
struct CarDetail: Identifiable, Codable, Equatable {
    var id = UUID()
    
    // Section 1 - Basic Info
    var carName = ""
    var model = ""
    var manufacturer = ""
    var year = ""
    var color = ""
    var vin = ""
    
    // Section 2 - Engine & Performance
    var engineType = ""
    var engineCapacity = ""
    var horsepower = ""
    var torque = ""
    var fuelEfficiency = ""
    
    // Section 3 - Ownership & Registration
    var ownerName = ""
    var ownerContact = ""
    var registrationNumber = ""
    var registrationDate = ""
    var previousOwners = ""
    
    // Section 4 - Features & Condition
    var transmission = ""
    var tireCondition = ""
    var batteryCondition = ""
    var paintCondition = ""
    var additionalFeatures = ""
    
    var imageData: Data? = nil
}

// MARK: - CAR STORE
class CarStore: ObservableObject {
    @Published var cars: [CarDetail] = [] {
        didSet { save() }
    }
    let key = "CarDetails"
    
    init() { load() }
    
    func add(_ car: CarDetail) { cars.append(car) }
    func delete(at offsets: IndexSet) { cars.remove(atOffsets: offsets) }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(cars) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([CarDetail].self, from: data) {
            cars = decoded
        }
    }
}


import SwiftUI

// MARK: - ADD CAR VIEW (Improved UI)
@available(iOS 15.0, *)
struct AddCarView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settings: SettingsStore
    var onSave: (CarDetail) -> Void
    @State private var car = CarDetail()
    @State private var image: UIImage?
    @State private var showingImagePicker = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {

                    // MARK: - Image Picker
                    VStack {
                        if let image = image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 180)
                                .cornerRadius(20)
                                .shadow(radius: 5)
                        } else {
                            Image(systemName: "car.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 180)
                                .foregroundColor(.green)
                                .background(Color.green.opacity(0.2))
                                .cornerRadius(20)
                        }
                        Button(action: { showingImagePicker.toggle() }) {
                            Label(settings.isArabic ? "اختر صورة" : "Select Image", systemImage: "photo")
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                                .foregroundColor(.white)
                                .cornerRadius(15)
                                .shadow(radius: 5)
                        }
                        .padding(.top, 5)
                    }
                    .padding(.horizontal)

                    // MARK: - Basic Info
                    VStack(spacing: 15) {
                        Text(settings.isArabic ? "المعلومات الأساسية" : "Basic Info")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 5)
                        Group {
                            IconTextField(icon: "car.fill", placeholder: settings.isArabic ? "اسم السيارة" : "Car Name", text: $car.carName)
                            IconTextField(icon: "tag.fill", placeholder: settings.isArabic ? "الطراز" : "Model", text: $car.model)
                            IconTextField(icon: "building.2.fill", placeholder: settings.isArabic ? "الشركة المصنعة" : "Manufacturer", text: $car.manufacturer)
                            IconTextField(icon: "calendar", placeholder: settings.isArabic ? "سنة الصنع" : "Year", text: $car.year)
                            IconTextField(icon: "paintpalette.fill", placeholder: settings.isArabic ? "اللون" : "Color", text: $car.color)
                            IconTextField(icon: "number", placeholder: settings.isArabic ? "رقم VIN" : "VIN", text: $car.vin)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // MARK: - Engine & Performance
                    VStack(spacing: 15) {
                        Text(settings.isArabic ? "المحرك والأداء" : "Engine & Performance")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 5)
                        Group {
                            IconTextField(icon: "gearshape.fill", placeholder: settings.isArabic ? "نوع المحرك" : "Engine Type", text: $car.engineType)
                            IconTextField(icon: "speedometer", placeholder: settings.isArabic ? "سعة المحرك" : "Engine Capacity", text: $car.engineCapacity)
                            IconTextField(icon: "bolt.fill", placeholder: settings.isArabic ? "القوة الحصانية" : "Horsepower", text: $car.horsepower)
                            IconTextField(icon: "gauge", placeholder: settings.isArabic ? "عزم الدوران" : "Torque", text: $car.torque)
                            IconTextField(icon: "fuelpump.fill", placeholder: settings.isArabic ? "استهلاك الوقود" : "Fuel Efficiency", text: $car.fuelEfficiency)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // MARK: - Ownership & Registration
                    VStack(spacing: 15) {
                        Text(settings.isArabic ? "الملكية والتسجيل" : "Ownership & Registration")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 5)
                        Group {
                            IconTextField(icon: "person.fill", placeholder: settings.isArabic ? "اسم المالك" : "Owner Name", text: $car.ownerName)
                            IconTextField(icon: "phone.fill", placeholder: settings.isArabic ? "رقم المالك" : "Owner Contact", text: $car.ownerContact)
                            IconTextField(icon: "number.square.fill", placeholder: settings.isArabic ? "رقم التسجيل" : "Registration Number", text: $car.registrationNumber)
                            IconTextField(icon: "calendar.badge.plus", placeholder: settings.isArabic ? "تاريخ التسجيل" : "Registration Date", text: $car.registrationDate)
                            IconTextField(icon: "person.2.fill", placeholder: settings.isArabic ? "عدد الملاك السابقين" : "Previous Owners", text: $car.previousOwners)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // MARK: - Features & Condition
                    VStack(spacing: 15) {
                        Text(settings.isArabic ? "المميزات والحالة" : "Features & Condition")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 5)
                        Group {
                            IconTextField(icon: "gear", placeholder: settings.isArabic ? "نوع النقل" : "Transmission", text: $car.transmission)
                            IconTextField(icon: "car.2.fill", placeholder: settings.isArabic ? "حالة الإطارات" : "Tire Condition", text: $car.tireCondition)
                            IconTextField(icon: "battery.100", placeholder: settings.isArabic ? "حالة البطارية" : "Battery Condition", text: $car.batteryCondition)
                            IconTextField(icon: "paintbrush.fill", placeholder: settings.isArabic ? "حالة الطلاء" : "Paint Condition", text: $car.paintCondition)
                            IconTextField(icon: "star.fill", placeholder: settings.isArabic ? "المميزات الإضافية" : "Additional Features", text: $car.additionalFeatures)
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    Spacer(minLength: 50)
                }
                .padding(.vertical)
            }
            .navigationTitle(settings.isArabic ? "إضافة سيارة" : "Add Car")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(settings.isArabic ? "حفظ" : "Save") {
                        if let img = image { car.imageData = img.jpegData(compressionQuality: 0.8) }
                        onSave(car)
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $image)
            }
        }
    }
}

// MARK: - Reusable IconTextField
struct IconTextField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 25)
            TextField(placeholder, text: $text)
                .padding(10)
                .background(Color.white)
                .cornerRadius(10)
        }
        .padding(.horizontal, 5)
        .shadow(color: Color.green.opacity(0.2), radius: 2, x: 0, y: 1)
    }
}

import SwiftUI

// MARK: - CAR DETAIL VIEW (Improved UI)
struct CarDetailView: View {
    var car: CarDetail
    @EnvironmentObject var settings: SettingsStore
    @State private var showingShare = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // MARK: - Car Image
                if let data = car.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 220)
                        .cornerRadius(20)
                        .shadow(radius: 5)
                        .padding(.top)
                } else {
                    Image(systemName: "car.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 220)
                        .foregroundColor(.green)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(20)
                        .shadow(radius: 5)
                        .padding(.top)
                }
                
                // MARK: - Section Card
                Group {
                    SectionCard(title: settings.isArabic ? "المعلومات الأساسية" : "Basic Info", icon: "info.circle") {
                        InfoRow(icon: "tag.fill", label: settings.isArabic ? "الاسم" : "Name", value: car.carName)
                        InfoRow(icon: "speedometer", label: settings.isArabic ? "الطراز" : "Model", value: car.model)
                        InfoRow(icon: "building.2.fill", label: settings.isArabic ? "الشركة المصنعة" : "Manufacturer", value: car.manufacturer)
                        InfoRow(icon: "calendar", label: settings.isArabic ? "السنة" : "Year", value: car.year)
                        InfoRow(icon: "paintpalette.fill", label: settings.isArabic ? "اللون" : "Color", value: car.color)
                        InfoRow(icon: "number", label: settings.isArabic ? "VIN" : "VIN", value: car.vin)
                    }
                    
                    SectionCard(title: settings.isArabic ? "المحرك والأداء" : "Engine & Performance", icon: "gearshape.fill") {
                        InfoRow(icon: "car.engine.fill", label: settings.isArabic ? "نوع المحرك" : "Engine Type", value: car.engineType)
                        InfoRow(icon: "speedometer", label: settings.isArabic ? "سعة المحرك" : "Engine Capacity", value: car.engineCapacity)
                        InfoRow(icon: "bolt.fill", label: settings.isArabic ? "القوة الحصانية" : "Horsepower", value: car.horsepower)
                        InfoRow(icon: "speedometer.medium", label: settings.isArabic ? "عزم الدوران" : "Torque", value: car.torque)
                        InfoRow(icon: "fuelpump.fill", label: settings.isArabic ? "استهلاك الوقود" : "Fuel Efficiency", value: car.fuelEfficiency)
                    }
                    
                    SectionCard(title: settings.isArabic ? "الملكية والتسجيل" : "Ownership & Registration", icon: "person.fill") {
                        InfoRow(icon: "person.fill", label: settings.isArabic ? "المالك" : "Owner", value: car.ownerName)
                        InfoRow(icon: "phone.fill", label: settings.isArabic ? "رقم الاتصال" : "Contact", value: car.ownerContact)
                        InfoRow(icon: "number", label: settings.isArabic ? "رقم التسجيل" : "Reg Number", value: car.registrationNumber)
                        InfoRow(icon: "calendar.circle.fill", label: settings.isArabic ? "تاريخ التسجيل" : "Reg Date", value: car.registrationDate)
                        InfoRow(icon: "person.3.fill", label: settings.isArabic ? "عدد الملاك السابقين" : "Previous Owners", value: car.previousOwners)
                    }
                    
                    SectionCard(title: settings.isArabic ? "المميزات والحالة" : "Features & Condition", icon: "star.fill") {
                        InfoRow(icon: "gear", label: settings.isArabic ? "نوع النقل" : "Transmission", value: car.transmission)
                        InfoRow(icon: "car.tire.2.fill", label: settings.isArabic ? "الإطارات" : "Tire", value: car.tireCondition)
                        InfoRow(icon: "battery.100", label: settings.isArabic ? "البطارية" : "Battery", value: car.batteryCondition)
                        InfoRow(icon: "paintbrush.fill", label: settings.isArabic ? "الطلاء" : "Paint", value: car.paintCondition)
                        InfoRow(icon: "star", label: settings.isArabic ? "المميزات الإضافية" : "Features", value: car.additionalFeatures)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(car.carName)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingShare.toggle() }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showingShare) {
            let info = """
            \(settings.isArabic ? "السيارة" : "Car"): \(car.carName)
            \(settings.isArabic ? "الطراز" : "Model"): \(car.model)
            \(settings.isArabic ? "الشركة المصنعة" : "Manufacturer"): \(car.manufacturer)
            \(settings.isArabic ? "السنة" : "Year"): \(car.year)
            \(settings.isArabic ? "اللون" : "Color"): \(car.color)
            \(settings.isArabic ? "VIN" : "VIN"): \(car.vin)
            """
            ActivityView(activityItems: [info])
        }
    }
}


// MARK: - Info Row Component
struct InfoRow: View {
    var icon: String
    var label: String
    var value: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 25)
            Text("\(label):")
                .fontWeight(.semibold)
            Spacer()
            Text(value)
                .foregroundColor(.gray)
        }
    }
}









import SwiftUI

// MARK: - CAR CONTENT VIEW (Stacked Card Style with Delete & Search + Navigation)
@available(iOS 15.0, *)
struct CarContentView: View {
    @StateObject var store = CarStore()
    @EnvironmentObject var settings: SettingsStore
    @State private var searchText = ""
    @State private var showingAdd = false

    // Filter cars based on search
    var filteredCars: [CarDetail] {
        if searchText.isEmpty { return store.cars }
        return store.cars.filter { $0.carName.lowercased().contains(searchText.lowercased()) }
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Background Gradient
                LinearGradient(colors: [Color.green.opacity(0.1), Color.mint.opacity(0.05)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 25) {
                        ForEach(filteredCars) { car in
                            ZStack {
                                // Navigation to Detail View
                                NavigationLink(destination: CarDetailView(car: car)) {
                                    StackedCarCard(car: car)
                                        .padding(.horizontal)
                                }
                                .buttonStyle(PlainButtonStyle()) // Remove default highlight

                                // Delete button overlay
                                HStack {
                                    Spacer()
                                    Button(action: {
                                        withAnimation {
                                            store.delete(car: car)
                                        }
                                    }) {
                                        Image(systemName: "trash.fill")
                                            .foregroundColor(.white)
                                            .padding()
                                            .background(Color.red)
                                            .clipShape(Circle())
                                            .shadow(radius: 3)
                                    }
                                    .padding(.trailing, 30)
                                }
                            }
                        }
                    }
                    .padding(.vertical)
                }

                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showingAdd.toggle() }) {
                            Image(systemName: "plus")
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                                .padding()
                                .background(LinearGradient(colors: [Color.green, Color.mint],
                                                           startPoint: .topLeading,
                                                           endPoint: .bottomTrailing))
                                .clipShape(Circle())
                                .shadow(color: Color.green.opacity(0.5), radius: 6, x: 0, y: 4)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle(settings.isArabic ? "تفاصيل السيارات" : "Car Details")
            .searchable(text: $searchText, prompt: settings.isArabic ? "ابحث عن سيارة..." : "Search cars...")
            .sheet(isPresented: $showingAdd) {
                AddCarView { newCar in
                    store.add(newCar)
                    showingAdd = false
                }
            }
        }
    }
}

// MARK: - Stacked Car Card View
struct StackedCarCard: View {
    var car: CarDetail

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Background Card
            RoundedRectangle(cornerRadius: 25)
                .fill(LinearGradient(colors: [Color.white, Color.white.opacity(0.9)],
                                     startPoint: .top,
                                     endPoint: .bottom))
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 10) {
                // Car Image
                ZStack(alignment: .topLeading) {
                    if let data = car.imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 180)
                            .clipped()
                            .cornerRadius(20)
                    } else {
                        Image(systemName: "car.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 180)
                            .foregroundColor(.green)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(20)
                    }

                    // Model Badge
                    Text(car.model)
                        .font(.caption)
                        .bold()
                        .padding(8)
                        .background(Color.green.opacity(0.8))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                        .padding(10)
                }

                // Car Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(car.carName)
                        .font(.title3)
                        .bold()
                        .foregroundColor(.black)

                    HStack(spacing: 15) {
                        Label(car.year, systemImage: "calendar")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Label(car.color, systemImage: "paintpalette")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Label(car.manufacturer, systemImage: "building.2.fill")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 10)
            }

            // Favorite Icon Placeholder
            Image(systemName: "heart")
                .foregroundColor(.pink)
                .padding(15)
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(), value: car.id)
    }
}

// MARK: - CarStore Delete Function
extension CarStore {
    func delete(car: CarDetail) {
        if let index = cars.firstIndex(of: car) {
            cars.remove(at: index)
        }
    }
}
