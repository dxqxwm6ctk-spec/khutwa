import { useEffect, useState, type ReactNode } from 'react'
import './App.css'

type Lang = 'ar' | 'en'
type Bi = [string, string]

const site = {
  nameAr: 'خِطوة',
  nameEn: 'Khutwa',
  supportEmail: 'support@khutwa.app',
  privacyEmail: 'privacy@khutwa.app',
  phone: '0770600234',
  whatsapp: '962770600234',
}

const copy = (value: Bi, lang: Lang) => value[lang === 'ar' ? 0 : 1]

function Logo() {
  return <img className="brand-icon" src="/khutwa-icon.png" alt="" />
}

function Header({ lang, setLang }: { lang: Lang; setLang: (lang: Lang) => void }) {
  return <header className="site-header"><div className="shell nav-wrap">
    <a className="brand" href="/"><Logo /><span><strong>{site.nameAr}</strong><small>{site.nameEn}</small></span></a>
    <nav className="desktop-nav" aria-label={copy(['التنقل', 'Navigation'], lang)}>
      <a href="/privacy">{copy(['الخصوصية', 'Privacy'], lang)}</a><a href="/terms">{copy(['الشروط', 'Terms'], lang)}</a><a href="/support">{copy(['الدعم', 'Support'], lang)}</a>
    </nav>
    <button className="language" onClick={() => setLang(lang === 'ar' ? 'en' : 'ar')} aria-label={copy(['تغيير اللغة', 'Change language'], lang)}>{lang === 'ar' ? 'EN' : 'عربي'} <span>◐</span></button>
  </div></header>
}

function Footer({ lang }: { lang: Lang }) {
  return <footer><div className="shell footer-grid"><div><a className="brand" href="/"><Logo /><span><strong>{site.nameAr}</strong><small>{site.nameEn}</small></span></a><p>{copy(['رعاية طبيعية أقرب إليك.', 'Physiotherapy care, closer to you.'], lang)}</p></div><div className="footer-links"><a href="/privacy">{copy(['سياسة الخصوصية', 'Privacy Policy'], lang)}</a><a href="/terms">{copy(['الشروط والأحكام', 'Terms of Service'], lang)}</a><a href="/delete-account">{copy(['حذف الحساب', 'Delete account'], lang)}</a><a href={`mailto:${site.supportEmail}`}>{site.supportEmail}</a></div><div className="copyright">{copy(['© 2026 خِطوة. جميع الحقوق محفوظة.', '© 2026 Khutwa. All rights reserved.'], lang)}</div></div></footer>
}

function Layout({ lang, setLang, children }: { lang: Lang; setLang: (lang: Lang) => void; children: ReactNode }) {
  useEffect(() => { document.documentElement.lang = lang; document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr' }, [lang])
  return <><Header lang={lang} setLang={setLang} /><main>{children}</main><Footer lang={lang} /></>
}

function Home({ lang }: { lang: Lang }) {
  return <>
    <section className="hero"><div className="shell hero-grid"><div className="hero-copy reveal"><span className="eyebrow">{copy(['العناية أقرب بخطوة', 'CARE, ONE STEP CLOSER'], lang)}</span><h1>{copy(['خِطوة، رعاية طبيعية تصل إليك.', 'Khutwa, physiotherapy that comes to you.'], lang)}</h1><p>{copy(['منصة تساعدك على الوصول إلى مقدمي العلاج الطبيعي الموثوقين وإدارة رحلتك العلاجية ببساطة ووضوح.', 'A thoughtful way to find trusted physiotherapy providers and manage your care journey with clarity.'], lang)}</p><div className="actions"><a className="button primary" href="/support">{copy(['تواصل مع الدعم', 'Contact support'], lang)} <span>←</span></a><a className="button quiet" href="/privacy">{copy(['خصوصيتك أولاً', 'Privacy first'], lang)}</a></div></div><div className="hero-art reveal delay"><div className="sun" /><div className="step step-one" /><div className="step step-two" /><div className="dot" /><div className="art-note"><span>01</span>{copy(['رحلة أوضح', 'A clearer journey'], lang)}</div></div></div></section>
    <section className="shell feature-strip"><div><span className="feature-number">01</span><h2>{copy(['موثوق', 'Trusted'], lang)}</h2><p>{copy(['معلومات واضحة ومقدمو خدمة يمكن الاعتماد عليهم.', 'Clear information and providers you can count on.'], lang)}</p></div><div><span className="feature-number">02</span><h2>{copy(['قريب', 'Closer'], lang)}</h2><p>{copy(['خدمة مصممة لتصل إلى احتياجك اليومي.', 'A service shaped around everyday needs.'], lang)}</p></div><div><span className="feature-number">03</span><h2>{copy(['محمي', 'Protected'], lang)}</h2><p>{copy(['نتعامل مع بياناتك بعناية وشفافية.', 'Your information is handled with care and transparency.'], lang)}</p></div></section>
    <section className="shell info-band"><div><span className="eyebrow">{copy(['مركز المعلومات', 'INFORMATION CENTER'], lang)}</span><h2>{copy(['كل ما تحتاجه في مكان واحد.', 'Everything you need, in one place.'], lang)}</h2></div><div className="info-links"><a href="/privacy"><span>◈</span>{copy(['كيف نحمي بياناتك؟', 'How we protect your data'], lang)} <b>↗</b></a><a href="/support"><span>✳</span>{copy(['تحتاج مساعدة؟', 'Need help?'], lang)} <b>↗</b></a><a href="/delete-account"><span>⌁</span>{copy(['حذف الحساب والبيانات', 'Delete your account and data'], lang)} <b>↗</b></a></div></section>
  </>
}

function Legal({ lang, kind }: { lang: Lang; kind: 'privacy' | 'terms' }) {
  const privacy = kind === 'privacy'
  const sections: [Bi, Bi][] = privacy ? [
    [['نظرة عامة', 'Overview'], ['توضح هذه السياسة كيف تجمع خِطوة المعلومات وتستخدمها وتحميها عند استخدام تطبيقاتنا وخدماتنا. باستخدام خِطوة، أنت توافق على الممارسات الموضحة هنا.', 'This policy explains how Khutwa collects, uses, and protects information when you use our apps and services. By using Khutwa, you agree to the practices described here.']],
    [['المعلومات التي نجمعها', 'Information we collect'], ['قد نجمع معلومات الحساب مثل الاسم ورقم الهاتف، ومعلومات الملف الصحي التي تدخلها أنت، وبيانات الحجز والموقع عند تفعيلها، ومعلومات تقنية ضرورية لتشغيل الخدمة وتحسينها.', 'We may collect account details such as your name and phone number, health profile information you provide, booking and location data when enabled, and technical information needed to operate and improve the service.']],
    [['كيف نستخدم معلوماتك', 'How we use information'], ['نستخدم المعلومات لإنشاء الحساب، وتنسيق الجلسات، والتواصل معك، وتوفير الدعم، وحماية المنصة من إساءة الاستخدام، والالتزام بالمتطلبات القانونية. لا نبيع معلوماتك الشخصية.', 'We use information to create accounts, coordinate sessions, communicate with you, provide support, protect the platform from misuse, and meet legal requirements. We do not sell your personal information.']],
    [['حقوقك وخياراتك', 'Your choices and rights'], ['يمكنك طلب الوصول إلى معلوماتك أو تصحيحها أو حذف حسابك. راجع صفحة حذف الحساب أو تواصل معنا عبر البريد أدناه. يمكنك أيضاً إدارة أذونات الموقع والإشعارات من إعدادات جهازك.', 'You may request access to, correction of, or deletion of your account information. See our account deletion page or contact us below. You can also manage location and notification permissions from your device settings.']],
  ] : [
    [['قبول الشروط', 'Acceptance'], ['باستخدام خِطوة، تؤكد أنك قرأت هذه الشروط وتوافق عليها. إذا لم توافق، يرجى عدم استخدام التطبيق.', 'By using Khutwa, you confirm that you have read and agree to these terms. If you do not agree, please do not use the app.']],
    [['الخدمة والمسؤولية الطبية', 'Service and medical responsibility'], ['خِطوة منصة لتنسيق خدمات العلاج الطبيعي المنزلية، وليست بديلاً عن الطوارئ الطبية أو التشخيص الطبي المستقل. مسؤولية مقدم الخدمة تقديم الرعاية المهنية وفق الأنظمة المعمول بها.', 'Khutwa coordinates at-home physiotherapy services; it is not a replacement for emergency care or independent medical diagnosis. Providers are responsible for delivering professional care under applicable regulations.']],
    [['الحجوزات والإلغاء', 'Bookings and cancellation'], ['تخضع المواعيد والتكاليف وسياسة الإلغاء للتفاصيل الظاهرة لك قبل تأكيد الحجز. قد نحد أو نوقف الحسابات التي تخالف هذه الشروط أو تسيء استخدام المنصة.', 'Appointments, charges, and cancellation rules are governed by the details shown before you confirm a booking. We may limit or suspend accounts that breach these terms or misuse the platform.']],
  ]
  return <PageIntro lang={lang} label={privacy ? ['بيان الخصوصية', 'PRIVACY'] : ['اتفاقية الاستخدام', 'TERMS']} title={privacy ? ['سياسة الخصوصية', 'Privacy Policy'] : ['الشروط والأحكام', 'Terms of Service']}><div className="legal-card">{sections.map(([title, body]) => <section className="legal-section" key={title[0]}><h2>{copy(title, lang)}</h2><p>{copy(body, lang)}</p></section>)}<p className="last-updated">{copy(['آخر تحديث: 28 سبتمبر 2026', 'Last updated: September 28, 2026'], lang)} · <a href={`mailto:${site.privacyEmail}`}>{site.privacyEmail}</a></p></div></PageIntro>
}

function Support({ lang }: { lang: Lang }) {
  return <PageIntro lang={lang} label={['نحن هنا للمساعدة', 'WE ARE HERE TO HELP']} title={['مركز الدعم', 'Support center']} description={['هل لديك سؤال عن الحساب أو الحجز أو استخدام التطبيق؟ أرسل لنا التفاصيل وسنعود إليك بأقرب وقت.', 'Have a question about your account, booking, or the app? Send us the details and we will get back to you soon.']}><div className="contact-grid"><a href={`mailto:${site.supportEmail}`} className="contact-card"><span className="contact-icon">✉</span><h2>{copy(['راسل فريق الدعم', 'Email support'], lang)}</h2><p>{site.supportEmail}</p></a><a href={`https://wa.me/${site.whatsapp}`} target="_blank" rel="noreferrer" className="contact-card"><span className="contact-icon">◌</span><h2>{copy(['واتساب الدعم', 'WhatsApp support'], lang)}</h2><p dir="ltr">{site.phone}</p></a></div><div className="note"><h2>{copy(['قبل مراسلتنا', 'Before contacting us'], lang)}</h2><p>{copy(['اذكر رقم الهاتف المرتبط بالحساب ونوع الجهاز ووصفاً مختصراً للمشكلة. لا ترسل كلمة المرور أو رموز التحقق.', 'Include the phone number linked to your account, your device type, and a short description. Never send your password or verification codes.'], lang)}</p></div></PageIntro>
}

function DeleteAccount({ lang }: { lang: Lang }) {
  return <PageIntro lang={lang} label={['التحكم ببياناتك', 'CONTROL YOUR DATA']} title={['حذف الحساب والبيانات', 'Account and data deletion']} description={['يمكنك حذف حساب خِطوة وبياناتك المرتبطة به من داخل التطبيق في أي وقت.', 'You can delete your Khutwa account and associated data from inside the app at any time.']}>
    <div className="legal-card">
      <section className="legal-section"><h2>{copy(['طريقة الحذف من التطبيق', 'Delete from the app'], lang)}</h2><ol><li>{copy(['افتح التطبيق وسجّل الدخول إلى حسابك.', 'Open the app and sign in to your account.'], lang)}</li><li>{copy(['افتح صفحة الحساب أو الإعدادات.', 'Open your profile or settings.'], lang)}</li><li>{copy(['اختر حذف الحساب، ثم أكّد الطلب من داخل التطبيق.', 'Choose Delete account, then confirm the request in the app.'], lang)}</li></ol></section>
      <section className="legal-section"><h2>{copy(['ما الذي سيُحذف؟', 'What is deleted?'], lang)}</h2><p>{copy(['نحذف الحساب وبيانات الملف الشخصي وسجل الحجوزات المرتبط به، باستثناء ما يلزم الاحتفاظ به قانونياً. قد نحتفظ بسجلات محدودة للمدة التي يفرضها القانون.', 'We delete the account, profile data, and associated booking history, except where retention is legally required. Limited records may be retained for the period required by law.'], lang)}</p></section>
      <section className="legal-section"><h2>{copy(['لا تستطيع الدخول؟', 'Cannot access your account?'], lang)}</h2><p>{copy(['إذا تعذّر عليك الدخول إلى التطبيق، تواصل مع الدعم عبر واتساب لمساعدتك في استعادة الوصول أو تقديم طلب الحذف.', 'If you cannot access the app, contact support on WhatsApp for help restoring access or submitting a deletion request.'], lang)} <a href={`https://wa.me/${site.whatsapp}`} target="_blank" rel="noreferrer">{site.phone}</a></p></section>
    </div>
  </PageIntro>
}

function PageIntro({ lang, label, title, description, children }: { lang: Lang; label: Bi; title: Bi; description?: Bi; children: ReactNode }) {
  return <section className="page"><div className="shell narrow"><div className="page-heading"><span className="eyebrow">{copy(label, lang)}</span><h1>{copy(title, lang)}</h1>{description && <p>{copy(description, lang)}</p>}</div>{children}</div></section>
}

function App() {
  const [lang, setLang] = useState<Lang>(() => navigator.language.toLowerCase().startsWith('ar') ? 'ar' : 'en')
  const path = window.location.pathname
  const page = path === '/privacy' ? <Legal lang={lang} kind="privacy" /> : path === '/terms' ? <Legal lang={lang} kind="terms" /> : path === '/support' ? <Support lang={lang} /> : path === '/delete-account' ? <DeleteAccount lang={lang} /> : <Home lang={lang} />
  return <Layout lang={lang} setLang={setLang}>{page}</Layout>
}

export default App