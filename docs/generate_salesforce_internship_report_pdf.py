wfrom reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import cm
from reportlab.platypus import PageBreak, Paragraph, SimpleDocTemplate, Spacer


OUTPUT_FILE = "docs/Salesforce_Subscription_Management_Internship_Report.pdf"


def build_styles():
    styles = getSampleStyleSheet()
    styles.add(
        ParagraphStyle(
            name="CenterTitle",
            parent=styles["Title"],
            alignment=1,
            fontSize=22,
            leading=28,
            spaceAfter=14,
        )
    )
    styles.add(
        ParagraphStyle(
            name="CenterBody",
            parent=styles["Normal"],
            alignment=1,
            fontSize=12,
            leading=16,
            spaceAfter=8,
        )
    )
    styles.add(
        ParagraphStyle(
            name="SectionHeading",
            parent=styles["Heading1"],
            fontSize=16,
            leading=20,
            spaceBefore=12,
            spaceAfter=8,
        )
    )
    styles.add(
        ParagraphStyle(
            name="SubHeading",
            parent=styles["Heading2"],
            fontSize=13,
            leading=17,
            spaceBefore=8,
            spaceAfter=6,
        )
    )
    styles.add(
        ParagraphStyle(
            name="Body",
            parent=styles["Normal"],
            fontSize=11,
            leading=15,
            spaceAfter=6,
        )
    )
    return styles


def p(text, style):
    return Paragraph(text, style)


def add_cover(story, s):
    story.append(Spacer(1, 2 * cm))
    story.append(p("AN INTERNSHIP REPORT", s["CenterTitle"]))
    story.append(p("On", s["CenterBody"]))
    story.append(p('"Salesforce Subscription Management"', s["CenterBody"]))
    story.append(Spacer(1, 0.8 * cm))
    story.append(
        p(
            "Submitted to the faculty of<br/>Computer Science &amp; Engineering",
            s["CenterBody"],
        )
    )
    story.append(
        p(
            "in partial fulfillment of the requirements for the Award of Degree of<br/>B.Tech. in Computer Science &amp; Engineering",
            s["CenterBody"],
        )
    )
    story.append(Spacer(1, 1 * cm))
    story.append(p("Submitted By", s["CenterBody"]))
    story.append(p("[Your Name]", s["CenterBody"]))
    story.append(
        p(
            "DEPARTMENT OF COMPUTER SCIENCE &amp; ENGINEERING<br/>"
            "TATYASAHEB KORE INSTITUTE OF ENGINEERING AND TECHNOLOGY, WARANANAGAR<br/>"
            "Academic Year 2025 - 2026",
            s["CenterBody"],
        )
    )
    story.append(PageBreak())


def add_certificate(story, s):
    story.append(p("CERTIFICATE", s["SectionHeading"]))
    story.append(
        p(
            "This is to certify that <b>[Your Full Name]</b>, Roll No. <b>[Roll No]</b>, Division "
            "<b>[Division]</b> has successfully completed Internship Course on "
            "<b>\"Salesforce Subscription Management\"</b> in <b>[Company Name]</b> as partial "
            "fulfillment of the requirement for B.Tech. (Computer Science &amp; Engineering) "
            "during the Academic Year 2025-26.",
            s["Body"],
        )
    )
    story.append(Spacer(1, 1.4 * cm))
    story.append(
        p(
            "Faculty Mentor/Supervisor: ____________________<br/>"
            "Internship Coordinator: ____________________<br/>"
            "Head, Department of CSE: ____________________<br/>"
            "Principal: ____________________",
            s["Body"],
        )
    )
    story.append(Spacer(1, 0.8 * cm))
    story.append(p("Date: ____________", s["Body"]))
    story.append(p("Place: ____________", s["Body"]))
    story.append(PageBreak())


def add_declaration(story, s):
    story.append(p("DECLARATION", s["SectionHeading"]))
    story.append(
        p(
            "I hereby declare that the project module on <b>\"Salesforce Subscription Management\"</b> "
            "completed by me at <b>[Company Name]</b> is my original work. I have not copied any "
            "material from other reports or sources without proper acknowledgment. I am ready to "
            "face consequences as deemed fit by the institute authorities if this declaration is "
            "found to be false.",
            s["Body"],
        )
    )
    story.append(Spacer(1, 1 * cm))
    story.append(p("Yours faithfully,", s["Body"]))
    story.append(p("[Your Name]", s["Body"]))
    story.append(PageBreak())


def add_acknowledgement(story, s):
    story.append(p("ACKNOWLEDGEMENT", s["SectionHeading"]))
    story.append(
        p(
            "I take pleasure in presenting my internship work carried out at <b>[Company Name]</b>. "
            "The internship period was an enriching experience both professionally and personally. "
            "I express my sincere gratitude to my industry mentor, faculty mentor, internship "
            "coordinator, Head of Department, and all staff members who supported and guided me "
            "throughout this project. I also thank my friends and colleagues for their moral and "
            "technical support.",
            s["Body"],
        )
    )
    story.append(Spacer(1, 1 * cm))
    story.append(p("Sincerely,", s["Body"]))
    story.append(p("[Your Name]", s["Body"]))
    story.append(PageBreak())


def add_index(story, s):
    story.append(p("INDEX", s["SectionHeading"]))
    lines = [
        "1. Introduction",
        "2. Requirement Analysis",
        "3. Software System Attributes (Technologies and Frameworks Used)",
        "4. System Design",
        "5. Coding / Implementation",
        "6. Graphical User Interface (GUI) Snapshots",
        "7. Conclusion",
        "8. Bibliography",
        "9. Appendix",
    ]
    for item in lines:
        story.append(p(item, s["Body"]))
    story.append(PageBreak())


def add_main_sections(story, s):
    story.append(p("1. Introduction", s["SectionHeading"]))
    story.append(p("1.1 Organization Overview", s["SubHeading"]))
    story.append(
        p(
            "[Company Name] is an IT organization focused on CRM and cloud solutions. "
            "During the internship period, practical exposure was gained in Salesforce "
            "administration and development, including data modeling, security, automation, "
            "and analytics.",
            s["Body"],
        )
    )
    story.append(p("1.2 Project Overview", s["SubHeading"]))
    story.append(
        p(
            "The project <b>Salesforce Subscription Management</b> is designed to manage the "
            "complete lifecycle of customer subscriptions. It helps teams track plans, start "
            "and end dates, billing cycles, renewal reminders, and subscription status "
            "(Active, Expired, Cancelled, Renewed). The solution improves visibility and "
            "reduces manual work through platform automation.",
            s["Body"],
        )
    )

    story.append(p("2. Requirement Analysis", s["SectionHeading"]))
    story.append(p("2.1 Data Requirement", s["SubHeading"]))
    story.append(
        p(
            "- Customer details (Name, Email, Phone, Account)<br/>"
            "- Subscription details (Plan, Start Date, End Date, Amount, Status)<br/>"
            "- Billing details (Billing cycle, Next billing date, Payment status)<br/>"
            "- Renewal details (Due date, Reminder status, Renewal outcome)",
            s["Body"],
        )
    )
    story.append(p("2.2 Functional Requirements", s["SubHeading"]))
    story.append(
        p(
            "- Manage subscription records (create/update/track)<br/>"
            "- Validate date and status logic<br/>"
            "- Send renewal alerts and follow-up tasks<br/>"
            "- Support role-based secure access<br/>"
            "- Generate reports and dashboards",
            s["Body"],
        )
    )
    story.append(p("2.3 Non-Functional Requirements", s["SubHeading"]))
    story.append(
        p(
            "Security, performance, usability, scalability, and reliability are prioritized "
            "for smooth daily operations in a cloud environment.",
            s["Body"],
        )
    )
    story.append(p("2.4 System Requirements", s["SubHeading"]))
    story.append(
        p(
            "<b>Hardware:</b> Intel i3+, 4 GB RAM+, 1 GB free storage<br/>"
            "<b>Software:</b> Windows 10/11, Salesforce Org, VS Code, Salesforce CLI, Chrome/Edge",
            s["Body"],
        )
    )
    story.append(PageBreak())

    story.append(p("3. Software System Attributes", s["SectionHeading"]))
    story.append(
        p(
            "<b>Salesforce Platform:</b> Core cloud CRM platform for implementation.<br/>"
            "<b>Apex:</b> Custom backend logic and trigger-based automation.<br/>"
            "<b>SOQL:</b> Query language used for record retrieval.<br/>"
            "<b>Flow Builder:</b> Low-code automation for renewals and notifications.<br/>"
            "<b>Validation Rules:</b> Data integrity and business rule enforcement.<br/>"
            "<b>Reports &amp; Dashboards:</b> Performance and subscription analytics.",
            s["Body"],
        )
    )

    story.append(p("4. System Design", s["SectionHeading"]))
    story.append(
        p(
            "The system uses modular design: Customer Management, Subscription Management, "
            "Billing &amp; Renewal, Automation, and Analytics modules. User actions create and "
            "update records, validations enforce constraints, and flows/triggers automate status "
            "changes and reminders. Dashboards provide summarized insights.",
            s["Body"],
        )
    )

    story.append(p("5. Coding / Implementation", s["SectionHeading"]))
    story.append(
        p(
            "Implementation tasks include object creation, field configuration, validation rules, "
            "Apex classes/triggers, automated flows for reminders, and report/dashboard setup.",
            s["Body"],
        )
    )

    story.append(p("6. GUI Snapshots", s["SectionHeading"]))
    story.append(
        p(
            "Attach screenshots for app home page, customer record page, subscription form, "
            "renewal flow, reports, and dashboard outputs.",
            s["Body"],
        )
    )

    story.append(p("7. Conclusion", s["SectionHeading"]))
    story.append(
        p(
            "The Salesforce Subscription Management project demonstrates practical use of Salesforce "
            "to automate subscription lifecycle handling. It improves data visibility, reduces "
            "manual follow-up, and supports better decision-making through analytics.",
            s["Body"],
        )
    )

    story.append(p("8. Bibliography", s["SectionHeading"]))
    story.append(
        p(
            "- https://developer.salesforce.com/docs/<br/>"
            "- https://trailhead.salesforce.com/<br/>"
            "- https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/<br/>"
            "- https://developer.salesforce.com/docs/atlas.en-us.soql_sosl.meta/soql_sosl/",
            s["Body"],
        )
    )

    story.append(p("9. Appendix", s["SectionHeading"]))
    story.append(
        p(
            "- Student Internship Program Application<br/>"
            "- Request Letter from Institute to Internship Provider<br/>"
            "- Student Daily Diary (Log) Records<br/>"
            "- Evaluation by Industry Supervisor<br/>"
            "- Evaluation by Institute Mentor<br/>"
            "- Student Feedback of Internship",
            s["Body"],
        )
    )


def build_pdf():
    doc = SimpleDocTemplate(
        OUTPUT_FILE,
        pagesize=A4,
        rightMargin=2 * cm,
        leftMargin=2 * cm,
        topMargin=2 * cm,
        bottomMargin=2 * cm,
        title="Salesforce Subscription Management Internship Report",
    )
    styles = build_styles()
    story = []
    add_cover(story, styles)
    add_certificate(story, styles)
    add_declaration(story, styles)
    add_acknowledgement(story, styles)
    add_index(story, styles)
    add_main_sections(story, styles)
    doc.build(story)


if __name__ == "__main__":
    build_pdf()
    print(f"PDF created: {OUTPUT_FILE}")
