// Stimulusを起動する。各コントローラーはここで作られたapplicationへ登録される。
import { Application } from "@hotwired/stimulus"

const application = Application.start()

// Configure Stimulus development experience
application.debug = false
window.Stimulus   = application

export { application }
