import React, { useState } from 'react';
import { Store, CheckCircle, AlertCircle } from 'lucide-react';
import { VendorInfoSection } from './VendorInfoSection';
import { ProductInfoSection } from './ProductInfoSection';
import { MarketingSection } from './MarketingSection';
import { AdditionalInfoSection } from './AdditionalInfoSection';
import { AgreementSection } from './AgreementSection';
import { VendorData } from '../types';
import { sendVendorEmail, validateVendorData } from '../lib/emailService';

export const QuoteWidget: React.FC = () => {
  const [vendorData, setVendorData] = useState<Partial<VendorData>>({
    businessType: [],
    productCategory: [],
    targetMarket: [],
    models: [],
    tiers: [],
    locations: [],
    date: new Date().toISOString().split('T')[0]
  });
  
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [isSubmitted, setIsSubmitted] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [validationErrors, setValidationErrors] = useState<string[]>([]);

  const handleFieldChange = (field: keyof VendorData, value: any) => {
    setVendorData(prev => ({
      ...prev,
      [field]: value
    }));
  };

  const handleSubmit = async () => {
    setIsSubmitting(true);
    setSubmitError(null);
    setValidationErrors([]);
    
    try {
      // Validate form data
      const validation = validateVendorData(vendorData);
      
      if (!validation.isValid) {
        setValidationErrors(validation.errors);
        setIsSubmitting(false);
        return;
      }
      
      // Send email with PDF attachment
      const result = await sendVendorEmail(vendorData as VendorData);
      
      if (result.success) {
        setIsSubmitted(true);
        console.log('Vendor application sent successfully:', result.emailId);
      } else {
        setSubmitError(result.message);
      }
    } catch (error) {
      console.error('Submission error:', error);
      setSubmitError('An unexpected error occurred. Please try again.');
    } finally {
      setIsSubmitting(false);
    }
  };

  if (isSubmitted) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-green-50 to-blue-50 flex items-center justify-center p-4">
        <div className="bg-white rounded-2xl shadow-xl p-8 max-w-md w-full text-center">
          <CheckCircle className="w-16 h-16 text-green-500 mx-auto mb-4" />
          <h2 className="text-2xl font-bold text-gray-800 mb-2">Quote Submitted!</h2>
          <p className="text-gray-600 mb-6">
            Thank you for your interest. We'll review your information and get back to you within 2 business days.
          </p>
          <button
            onClick={() => {
              setIsSubmitted(false);
              setSubmitError(null);
              setValidationErrors([]);
              setVendorData({
                businessType: [],
                productCategory: [],
                targetMarket: [],
                models: [],
                tiers: [],
                locations: [],
                date: new Date().toISOString().split('T')[0]
              });
            }}
            className="bg-blue-600 text-white px-6 py-2 rounded-lg hover:bg-blue-700 transition-colors"
          >
            Submit Another Quote
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-blue-50 py-8 px-4">
      <div className="max-w-4xl mx-auto">
        {/* Header */}
        <div className="text-center mb-8">
          <div className="flex items-center justify-center gap-3 mb-4">
            <Store className="w-8 h-8 text-blue-600" />
            <h1 className="text-3xl font-bold text-gray-800">OneShopCentrale</h1>
          </div>
          <p className="text-lg text-gray-600">Vendor Onboarding & Pricing Quote</p>
        </div>
        
        {/* Error Messages */}
        {validationErrors.length > 0 && (
          <div className="bg-red-50 border border-red-200 rounded-lg p-4 mb-6">
            <div className="flex items-start">
              <AlertCircle className="w-5 h-5 text-red-500 mt-0.5 mr-3 flex-shrink-0" />
              <div>
                <h3 className="text-red-800 font-medium mb-2">Please fix the following errors:</h3>
                <ul className="text-red-700 text-sm space-y-1">
                  {validationErrors.map((error, index) => (
                    <li key={index} className="flex items-start">
                      <span className="w-1 h-1 bg-red-500 rounded-full mt-2 mr-2 flex-shrink-0"></span>
                      {error}
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          </div>
        )}
        
        {submitError && (
          <div className="bg-red-50 border border-red-200 rounded-lg p-4 mb-6">
            <div className="flex items-start">
              <AlertCircle className="w-5 h-5 text-red-500 mt-0.5 mr-3 flex-shrink-0" />
              <div>
                <h3 className="text-red-800 font-medium mb-1">Submission Error</h3>
                <p className="text-red-700 text-sm">{submitError}</p>
              </div>
            </div>
          </div>
        )}
        
        {/* Form Sections */}
        <div className="space-y-8">
          <VendorInfoSection
            data={vendorData}
            onChange={handleFieldChange}
          />
          
          <ProductInfoSection
            data={vendorData}
            onChange={handleFieldChange}
          />
          
          <MarketingSection
            data={vendorData}
            onChange={handleFieldChange}
          />
          
          <AdditionalInfoSection
            data={vendorData}
            onChange={handleFieldChange}
          />
          
          <AgreementSection
            data={vendorData}
            onChange={handleFieldChange}
            onSubmit={handleSubmit}
            isSubmitting={isSubmitting}
          />
        </div>
      </div>
    </div>
  );
};