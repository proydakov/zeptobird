//
//  resource.m
//  zeptobird
//
//  Created by Admin on 04.09.16.
//  Copyright © 2016 proydakov. All rights reserved.
//

#import <Foundation/Foundation.h>
#include "ios_resource.h"

#include <fstream>
#include <iostream>

namespace {
    std::string build_file_path(const std::string& name)
    {
        NSURL *url = [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
        if (nil == url) {
            std::cerr << "build_file_path: document directory not found" << std::endl;
            return {};
        }

        NSString *fn = [[NSString alloc] initWithCString:name.c_str() encoding:NSUTF8StringEncoding];
        NSString *path = [url.path stringByAppendingPathComponent:fn];
        if (nil == path) {
            std::cerr << "build_file_path: failed to build path for: " << name << std::endl;
            return {};
        }

        const char *utf8 = [path UTF8String];
        if (nullptr == utf8) {
            return {};
        }

        return std::string(utf8);
    }
}

ios_resource::~ios_resource()
{
}

std::string ios_resource::get_text_resource(const std::string& filepath) const
{
    //separate extension and filename:

    std::cout << "get_text_resource: " << filepath << std::endl;

    const size_t slash = filepath.find_last_of('/');
    const std::string filename = (std::string::npos == slash) ? filepath : filepath.substr(slash + 1);

    NSString *fn = nil;
    NSString *ext = nil;

    const size_t dot = filename.find_last_of('.');
    if (std::string::npos == dot) {
        fn = [[NSString alloc] initWithCString:filename.c_str() encoding:NSUTF8StringEncoding];
    }
    else {
        const std::string baseFileName = filename.substr(0, dot);
        const std::string extension = filename.substr(dot + 1);

        fn = [[NSString alloc] initWithCString:baseFileName.c_str() encoding:NSUTF8StringEncoding];
        ext = [[NSString alloc] initWithCString:extension.c_str() encoding:NSUTF8StringEncoding];
    }

    NSString *path = [[NSBundle mainBundle] pathForResource:fn ofType:ext];
    if (nil == path) {
        std::cerr << "get_text_resource: resource not found: " << filepath << std::endl;
        return {};
    }

    //load
    NSString *content = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
    if (nil == content) {
        std::cerr << "get_text_resource: failed to read: " << filepath << std::endl;
        return {};
    }

    const char *sources = [content UTF8String];
    if (nullptr == sources) {
        return {};
    }

    return std::string(sources);
}

void ios_resource::save_text_data(const std::string& name, const std::string& data)
{
    auto filepath = build_file_path(name);
    std::cout << "save_text_data: " << filepath << std::endl;

    std::ofstream fstream(filepath);
    fstream << data;
    fstream.close();
}

std::string ios_resource::load_text_data(const std::string& name) const
{
    auto filepath = build_file_path(name);
    std::cout << "load_text_data: " << filepath << std::endl;

    std::ifstream fstream(filepath);
    std::string str((std::istreambuf_iterator<char>(fstream)), std::istreambuf_iterator<char>());
    fstream.close();

    return str;
}
