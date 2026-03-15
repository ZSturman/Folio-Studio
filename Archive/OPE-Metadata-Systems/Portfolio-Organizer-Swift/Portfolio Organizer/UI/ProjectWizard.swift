import SwiftUI
import Foundation

struct ProjectWizard: View {
    @ObservedObject var wiz: WizardCoordinator
    let dir: URL
    let config: Config

    // Collapsible section labels
    private let stepLabels: [(title: String, systemImage: String)] = [
        ("General", "person.text.rectangle"),
        ("Classification", "tag"),
        ("Thumbnail", "photo"),
        ("Resources", "folder"),
        ("Collections", "book"),
        ("Review", "checkmark.seal")
    ]

    // Expansion state for each section
    @State private var isGeneralExpanded: Bool = true
    @State private var isClassificationExpanded: Bool = true
    @State private var isThumbnailExpanded: Bool = true
    @State private var isResourcesExpanded: Bool = true
    @State private var isCollectionsExpanded: Bool = true
    @State private var isReviewExpanded: Bool = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                DisclosureGroup(isExpanded: $isGeneralExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        GeneralInfoTab(wiz: wiz, config: config, projectDir: dir)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isGeneralExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[0].title, systemImage: stepLabels[0].systemImage)
                        .font(.headline)
                }

                Divider()

                DisclosureGroup(isExpanded: $isClassificationExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        ClassificationTab(wiz: wiz, config: config)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isClassificationExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[1].title, systemImage: stepLabels[1].systemImage)
                        .font(.headline)
                }

                Divider()

                DisclosureGroup(isExpanded: $isThumbnailExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        ThumbnailTab(wiz: wiz, projectDir: dir)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isThumbnailExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[2].title, systemImage: stepLabels[2].systemImage)
                        .font(.headline)
                }

                Divider()

                DisclosureGroup(isExpanded: $isResourcesExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        ResourcesTab(wiz: wiz, projectDir: dir)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isResourcesExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[3].title, systemImage: stepLabels[3].systemImage)
                        .font(.headline)
                }

                Divider()

                DisclosureGroup(isExpanded: $isCollectionsExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        CollectionItemsTab(wiz: wiz, projectDir: dir)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isCollectionsExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[4].title, systemImage: stepLabels[4].systemImage)
                        .font(.headline)
                }

                Divider()

                DisclosureGroup(isExpanded: $isReviewExpanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        ReviewTab(wiz: wiz, projectDir: dir)
                            .padding(.top, 4)
                        HStack {
                            Spacer()
                            Button("Done") {
                                withAnimation { isReviewExpanded = false }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } label: {
                    Label(stepLabels[5].title, systemImage: stepLabels[5].systemImage)
                        .font(.headline)
                }
            }
            .padding()
        }
    }
    
  
}
