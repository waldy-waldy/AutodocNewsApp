//
//  NewsWebViewController.swift
//  NewsApp
//
//  Created by neoviso on 24.08.26.
//

import UIKit
import WebKit

final class NewsWebViewController: UIViewController {

    private let url: URL
    private let webView = WKWebView()
    
    private let loaderImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "Loader"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    init(url: URL, title: String) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "PrimaryColor")
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        
        webView.navigationDelegate = self
        view.addSubview(loaderImageView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loaderImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loaderImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            loaderImageView.widthAnchor.constraint(equalToConstant: 60),
            loaderImageView.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        setLoaderHidden(false)
        webView.load(URLRequest(url: url))
    }
    
    private func setLoaderHidden(_ hidden: Bool) {
        loaderImageView.isHidden = hidden
        if hidden {
            loaderImageView.layer.removeAnimation(forKey: "rotation")
        } else {
            let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotation.fromValue = 0
            rotation.toValue = CGFloat.pi * 2
            rotation.duration = 1
            rotation.repeatCount = .infinity
            loaderImageView.layer.add(rotation, forKey: "rotation")
        }
    }
}

extension NewsWebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        setLoaderHidden(true)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleLoadError(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleLoadError(error)
    }

    private func handleLoadError(_ error: Error) {
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain, nsError.code == NSURLErrorCancelled {
            return
        }
        setLoaderHidden(true)
        ErrorView.show(
            on: view,
            title: "Не удалось открыть статью",
            message: "Проверьте интернет и попробуйте ещё раз"
        ) { [weak self] in
            guard let self else { return }
            self.setLoaderHidden(false)
            self.webView.load(URLRequest(url: self.url))
        }
    }
}
